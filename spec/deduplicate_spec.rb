require 'rspec'
require 'digest'
require 'fileutils'
require 'json'
require 'open3'
require 'rbconfig'
require 'tmpdir'
require 'yaml'

# Runs the real program, with a temporary current folder and cache folder.
RSpec.describe 'deduplicate' do
  let(:program) { File.expand_path('../deduplicate', __dir__) }
  let(:base) { File.realpath(Dir.mktmpdir) }
  let(:cache_home) { File.join(base, 'cache') }
  let(:cache_folder) { File.join(cache_home, 'deduplicate') }
  let(:cache_file) { File.join(cache_folder, 'hash_cache.json') }
  let(:media) { File.join(base, 'media') }

  before { Dir.mkdir(media) }

  after { FileUtils.remove_entry(base) }

  def write(name, content)
    File.join(media, name).tap { |path| File.binwrite(path, content) }
  end

  def settings(text)
    File.join(base, 'settings.yaml').tap { |path| File.write(path, text) }
  end

  def run_with(file, *options, env: {})
    env = { 'XDG_CACHE_HOME' => cache_home }.merge(env)
    Open3.capture2e(env, RbConfig.ruby, program, *options, file, chdir: base)
  end

  def deduplicate(*options, folders: [media], env: {})
    output, status = run_with(settings({ 'directories' => folders }.to_yaml), *options, env: env)
    expect(status).to be_success, output
    output
  end

  def cached
    JSON.parse(File.read(cache_file))
  end

  def entry_for(path, hash)
    stat = File.lstat(path)
    {
      'algorithm' => 'SHA-512',
      'size' => stat.size,
      'mtime_ns' => stat.mtime.to_i * 1_000_000_000 + stat.mtime.nsec,
      'inode' => stat.ino,
      'device' => stat.dev,
      'hash' => hash
    }
  end

  it 'keeps a file whose content changed after it was cached' do
    write('a', 'same')
    changed = write('b', 'same')
    deduplicate('--dry-run')
    File.write(changed, 'uniq')
    later = File.mtime(changed) + 1
    File.utime(later, later, changed)

    deduplicate

    expect(Dir.children(media)).to contain_exactly('a', 'b')
    expect(cached[changed]['hash']).to eq(Digest::SHA512.hexdigest('uniq'))
  end

  it 'does not use the old cache file in the current folder' do
    paths = [write('a', 'one'), write('b', 'two')]
    old_cache = File.join(base, 'hash_cache.json')
    old_text = paths.to_h { |path| [path, entry_for(path, '0' * 128)] }.to_json
    File.write(old_cache, old_text)

    deduplicate('--dry-run')

    expect(cached.transform_values { |entry| entry['hash'] })
      .to eq(paths[0] => Digest::SHA512.hexdigest('one'), paths[1] => Digest::SHA512.hexdigest('two'))
    expect(File.read(old_cache)).to eq(old_text)
  end

  it 'compares the bytes before it trusts equal hashes' do
    paths = [write('a', 'one'), write('b', 'two')]
    deduplicate
    false_cache = paths.to_h { |path| [path, entry_for(path, '0' * 128)] }
    File.write(cache_file, false_cache.to_json)

    expect(deduplicate).to include('Kept:')
    expect(Dir.children(media)).to contain_exactly('a', 'b')
  end

  it 'deletes real duplicates and leaves links alone' do
    target = File.join(base, 'target')
    File.write(target, 'same')
    %w[a b c].each { |name| write(name, 'same') }
    write('other', 'diff')
    File.symlink(target, File.join(media, 'link'))

    deduplicate

    expect(Dir.children(media)).to contain_exactly('a', 'link', 'other')
    expect(File.symlink?(File.join(media, 'link'))).to be true
    expect(File.read(target)).to eq('same')
  end

  it 'never treats one file as two' do
    write('a', 'same')
    parent_link = File.join(base, 'parent')
    File.symlink(base, parent_link)

    output = deduplicate(folders: [media, File.join(parent_link, 'media')])

    expect(output).to eq('')
    expect(Dir.children(media)).to eq(['a'])
  end

  it 'escapes control characters in file names' do
    %w[a b].each { |name| write("#{name}\n\e[31m", 'same') }

    output = deduplicate('--verbose')

    expect(output).to include('b\n\e[31m')
    expect(output).not_to include("\e")
  end

  it 'handles names outside ASCII when the locale is C' do
    write("a\u00E9", 'same')
    write("b\xFF".b, 'same')

    deduplicate(env: { 'LC_ALL' => 'C', 'LANG' => 'C' })

    expect(Dir.children(media).size).to eq(1)
  end

  ["directories: [!ruby/object:Object {}]\n", "directories: [5]\n"].each do |text|
    it "refuses the settings #{text.inspect}" do
      output, status = run_with(settings(text))
      expect(status.exitstatus).to eq(1)
      expect(output).to match(/\A(Failed to parse|Every entry).*\n\z/)
    end
  end

  it 'replaces a cache file that is not valid JSON' do
    paths = [write('a', 'one'), write('b', 'two')]
    FileUtils.mkdir_p(cache_folder, mode: 0o700)
    File.write(cache_file, 'not JSON')

    deduplicate

    expect(cached.keys).to match_array(paths)
  end

  it 'replaces an entry that is a bare string' do
    path = write('a', 'one')
    write('b', 'two')
    FileUtils.mkdir_p(cache_folder, mode: 0o700)
    File.write(cache_file, { path => Digest::SHA512.hexdigest('two') }.to_json)

    deduplicate

    expect(cached[path]).to eq(entry_for(path, Digest::SHA512.hexdigest('one')))
  end

  it 'prints no debug lines and deletes nothing in a dry run' do
    paths = [write('a', 'same'), write('b', 'same')]

    expect(deduplicate('--dry-run')).to eq(
      "Duplicate found: #{paths[1].inspect} (original: #{paths[0].inspect})\n" \
      "  Dry run: Would delete #{paths[1].inspect}\n"
    )
    expect(Dir.children(media).size).to eq(2)
  end

  describe 'its arguments' do
    before { %w[a b].each { |name| write(name, 'same') } }

    let(:file) { settings({ 'directories' => [media] }.to_yaml) }

    def expect_usage(*arguments, env: {})
      env = { 'XDG_CACHE_HOME' => cache_home }.merge(env)
      output, status = Open3.capture2e(env, RbConfig.ruby, program, *arguments, chdir: base)
      expect(status.exitstatus).to eq(1)
      expect(output).to include('Usage: deduplicate [options] <yaml_file>')
      expect(Dir.children(media)).to contain_exactly('a', 'b')
    end

    it 'are refused when an option after the file would be ignored' do
      expect_usage(file, '--dry-run', env: { 'POSIXLY_CORRECT' => '1' })
    end

    it 'are refused when there is no file, or more than one' do
      expect_usage
      expect_usage(file, file)
    end
  end

  describe 'the lock' do
    let(:lock_file) { File.join(cache_folder, 'lock') }

    before { %w[a b].each { |name| write(name, 'same') } }

    # The first run starts a second one just before its first delete.
    it 'is held while a run deletes files' do
      nested = File.join(base, 'nested.rb')
      File.write(nested, <<~RUBY)
        File.singleton_class.prepend(Module.new do
          def unlink(path)
            if path == ENV['WATCHED']
              system({ 'RUBYOPT' => nil }, #{RbConfig.ruby.dump}, #{program.dump}, 'settings.yaml')
              puts "second run: \#{$?.exitstatus}"
              $stdout.flush
            end
            super
          end
        end)
      RUBY

      output = deduplicate(env: { 'RUBYOPT' => "-r#{nested}", 'WATCHED' => File.join(media, 'b') })

      expect(output).to match(/\AAnother run is in progress\..*\nsecond run: 1\nDuplicate found/)
      expect(Dir.children(media)).to eq(['a'])
    end

    it 'is private and is free again after a run' do
      deduplicate('--dry-run')
      expect(File.stat(lock_file).mode & 0o777).to eq(0o600)
      expect(deduplicate).to include('Deleted')
    end

    it 'is refused when its file is a link' do
      FileUtils.mkdir_p(cache_folder, mode: 0o700)
      target = File.join(base, 'target')
      File.symlink(target, lock_file)
      output, status = run_with(settings({ 'directories' => [media] }.to_yaml))
      expect(status.exitstatus).to eq(1)
      expect(output).to include('Cannot use the cache folder')
      expect(File.exist?(target)).to be false
    end
  end

  describe 'the cache folder' do
    def expect_refusal(reason)
      output, status = run_with(settings({ 'directories' => [media] }.to_yaml))
      expect(status.exitstatus).to eq(1)
      expect(output).to include('Cannot use the cache folder', reason)
      expect(Dir.children(media)).to contain_exactly('a', 'b')
    end

    before { %w[a b].each { |name| write(name, 'same') } }

    it 'is private, and so is the cache file' do
      deduplicate
      expect(File.stat(cache_folder).mode & 0o777).to eq(0o700)
      expect(File.stat(cache_file).mode & 0o777).to eq(0o600)
    end

    it 'is made private when others can only read it' do
      FileUtils.mkdir_p(cache_folder)
      File.chmod(0o755, cache_folder)
      deduplicate
      expect(File.stat(cache_folder).mode & 0o777).to eq(0o700)
    end

    ['', 'relative'].each do |value|
      it "is under the home folder when XDG_CACHE_HOME is #{value.inspect}" do
        deduplicate(env: { 'XDG_CACHE_HOME' => value, 'HOME' => File.join(base, 'home') })
        expect(File.file?(File.join(base, 'home/.cache/deduplicate/hash_cache.json'))).to be true
      end
    end

    it 'is refused when it is a symbolic link' do
      Dir.mkdir(cache_home)
      Dir.mkdir(File.join(base, 'elsewhere'), 0o700)
      File.symlink(File.join(base, 'elsewhere'), cache_folder)
      expect_refusal('symbolic link')
    end

    [0o720, 0o702].each do |mode|
      it "is refused when its mode is #{mode.to_s(8)}" do
        FileUtils.mkdir_p(cache_folder)
        File.chmod(mode, cache_folder)
        expect_refusal('group or others can write to it')
      end
    end

    it 'is refused when another user owns it' do
      skip 'only root can give a folder to another user' unless Process.uid.zero?

      FileUtils.mkdir_p(cache_folder, mode: 0o700)
      File.chown(12_345, nil, cache_folder)
      expect_refusal('another user owns it')
    end
  end
end
