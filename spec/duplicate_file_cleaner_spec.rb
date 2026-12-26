require 'rspec'
require 'fileutils'
require 'tmpdir'
require_relative '../lib/duplicate_file_cleaner'
require_relative '../lib/cache_manager'

RSpec.describe DuplicateFileCleaner do
  let(:test_dir) { 'test_dir' }
  let(:cache_file) { 'test_cache.json' }
  let(:cache_manager) { CacheManager.new(cache_file) }
  let(:cleaner) { DuplicateFileCleaner.new(cache_manager) }

  before do
    FileUtils.mkdir_p(test_dir)
  end

  after do
    FileUtils.rm_rf(test_dir)
    File.delete(cache_file) if File.exist?(cache_file)
  end

  def create_file(path, content)
    File.write(path, content)
  end

  describe '#file_hash' do
    it 'calculates and caches the hash of a file' do
      file_path = File.join(test_dir, 'file1.txt')
      create_file(file_path, 'test content')

      hash = cleaner.file_hash(file_path)
      expect(hash).to eq(Digest::SHA512.hexdigest('test content'))

      stat = File.lstat(file_path)
      expect(cache_manager.fetch(file_path)).to eq(
        'algorithm' => 'SHA-512',
        'size' => 12,
        'mtime_ns' => stat.mtime.to_i * 1_000_000_000 + stat.mtime.nsec,
        'inode' => stat.ino,
        'device' => stat.dev,
        'hash' => hash
      )
    end
  end

  describe '#process_duplicates' do
    it 'does not delete unique files' do
      file1 = File.join(test_dir, 'file1.txt')
      create_file(file1, 'unique content')

      cleaner.process_duplicates([test_dir], false, false)
      expect(File.exist?(file1)).to be true
    end

    it 'detects and deletes duplicates, retaining only the first encountered file' do
      file1 = File.join(test_dir, 'file1.txt')
      file2 = File.join(test_dir, 'file2.txt')

      create_file(file1, 'duplicate content')
      create_file(file2, 'duplicate content')

      cleaner.process_duplicates([test_dir], false, false)

      remaining_files = Dir.glob("#{test_dir}/*")
      expect(remaining_files.size).to eq(1)
      expect(remaining_files).to include(file1).or include(file2)
    end

    it 'does not delete files in dry-run mode' do
      file1 = File.join(test_dir, 'file1.txt')
      file2 = File.join(test_dir, 'file2.txt')

      create_file(file1, 'duplicate content')
      create_file(file2, 'duplicate content')

      cleaner.process_duplicates([test_dir], true, false)
      expect(File.exist?(file1)).to be true
      expect(File.exist?(file2)).to be true
    end

    it 'handles files with unique sizes without hashing' do
      file1 = File.join(test_dir, 'file1.txt')
      file2 = File.join(test_dir, 'file2.txt')

      create_file(file1, 'unique content 1')
      create_file(file2, 'unique content 2')

      cleaner.process_duplicates([test_dir], false, false)
      expect(File.exist?(file1)).to be true
      expect(File.exist?(file2)).to be true
    end

    it 'retains only one copy of each duplicate and deletes all others' do
      file1 = File.join(test_dir, 'file1.txt')
      file2 = File.join(test_dir, 'file2.txt')
      file3 = File.join(test_dir, 'file3.txt')

      create_file(file1, 'duplicate content')
      create_file(file2, 'duplicate content')
      create_file(file3, 'duplicate content')

      cleaner.process_duplicates([test_dir], false, false)

      remaining_files = Dir.glob("#{test_dir}/*")
      expect(remaining_files.size).to eq(1)
      expect(remaining_files).to include(file1).or include(file2).or include(file3)
    end

    it 'does not delete files with different content even if they have the same size' do
      file1 = File.join(test_dir, 'file1.txt')
      file2 = File.join(test_dir, 'file2.txt')

      create_file(file1, 'unique content 1')
      create_file(file2, 'unique content 2')

      cleaner.process_duplicates([test_dir], false, false)

      expect(File.exist?(file1)).to be true
      expect(File.exist?(file2)).to be true
    end

    it 'correctly deletes all duplicate files while retaining one per unique hash' do
      file1 = File.join(test_dir, 'file1.txt')
      file2 = File.join(test_dir, 'file2.txt')
      file3 = File.join(test_dir, 'file3.txt')
      file4 = File.join(test_dir, 'file4.txt')

      create_file(file1, 'duplicate content')
      create_file(file2, 'duplicate content')
      create_file(file3, 'different content')
      create_file(file4, 'duplicate content')

      cleaner.process_duplicates([test_dir], false, false)

      remaining_files = Dir.glob("#{test_dir}/*")
      expect(remaining_files.size).to eq(2)
      expect(remaining_files).to include(file1).or include(file2).or include(file4)
      expect(remaining_files).to include(file3)
    end

    it 'correctly handles files with the same size but different hashes' do
      file1 = File.join(test_dir, 'file1.txt')
      file2 = File.join(test_dir, 'file2.txt')
      file3 = File.join(test_dir, 'file3.txt')

      create_file(file1, 'content A') # Hash1
      create_file(file2, 'content B') # Hash2
      create_file(file3, 'content A') # Hash1 (duplicate of file1)

      cleaner.process_duplicates([test_dir], false, false)

      remaining_files = Dir.glob("#{test_dir}/*")
      expect(remaining_files.size).to eq(2)
      expect(remaining_files).to include(file1).or include(file3) # One of the duplicates retained
      expect(remaining_files).to include(file2) # Unique content retained
    end

    it 'handles symbolic links correctly (does not delete original when symlink is found)' do
      file1 = File.join(test_dir, 'file1.txt')
      symlink = File.join(test_dir, 'symlink.txt')

      create_file(file1, 'linked content')
      FileUtils.ln_s(file1, symlink) # Create symbolic link

      cleaner.process_duplicates([test_dir], false, false)

      expect(File.exist?(file1)).to be true
      expect(File.symlink?(symlink)).to be true
    end
  end

  describe 'rules that protect files' do
    let(:folder) { File.realpath(Dir.mktmpdir) }

    after { FileUtils.remove_entry(folder) }

    def path(name)
      File.join(folder, name)
    end

    def write(name, content)
      path(name).tap { |file| File.binwrite(file, content) }
    end

    def clean(directories = [folder], dry_run: false, verbose: false)
      cleaner.process_duplicates(directories, dry_run, verbose)
    end

    def count_hashes
      count = 0
      allow(Digest::SHA512).to receive(:new).and_wrap_original do |original|
        count += 1
        original.call
      end
      yield
      count
    end

    # Runs the block once, just after the two files are compared.
    def after_compare(&change)
      allow(FileUtils).to receive(:compare_stream).and_wrap_original do |original, *files|
        original.call(*files).tap { change&.call }.tap { change = nil }
      end
    end

    it 'leaves exactly the first of many identical files' do
      ('a'..'e').each { |name| write(name, 'same') }
      expect { clean }.to output.to_stdout
      expect(Dir.children(folder)).to eq(['a'])
    end

    it 'keeps the file that is met first across folders' do
      %w[z y].each { |name| Dir.mkdir(path(name)) }
      write('z/file', 'same')
      write('y/file', 'same')
      expect { clean([path('z'), path('y')]) }.to output.to_stdout
      expect(File.exist?(path('z/file'))).to be true
      expect(File.exist?(path('y/file'))).to be false
    end

    it 'does not hash a file whose size no other file has' do
      write('a', '1')
      write('b', '22')
      expect(count_hashes { clean }).to eq(0)
    end

    it 'hashes the first file of a size once a second one turns up' do
      write('a', 'one')
      write('b', 'two')
      expect(count_hashes { clean }).to eq(2)
      expect(cache_manager.fetch(path('a'))['hash']).to eq(Digest::SHA512.hexdigest('one'))
    end

    describe 'the cache' do
      before do
        write('a', 'one')
        write('b', 'two')
        write('c', 'four')
        clean
      end

      it 'is used when nothing changed' do
        expect(count_hashes { clean }).to eq(0)
      end

      it 'is not used after the size changed' do
        write('b', 'five')
        # The other file of the new size has never needed a hash before.
        expect(count_hashes { clean }).to eq(2)
        expect(cache_manager.fetch(path('b'))['hash']).to eq(Digest::SHA512.hexdigest('five'))
      end

      it 'is not used after the modification time changed by one nanosecond' do
        mtime = File.mtime(path('b'))
        File.utime(mtime, mtime + Rational(1, 1_000_000_000), path('b'))
        expect(count_hashes { clean }).to eq(1)
      end

      it 'is not used after the inode changed' do
        mtime = File.mtime(path('b'))
        Dir.mktmpdir(nil, File.dirname(folder)) do |other|
          replacement = File.join(other, 'b')
          File.write(replacement, 'two')
          File.utime(mtime, mtime, replacement)
          File.rename(replacement, path('b'))
        end
        expect(File.mtime(path('b'))).to eq(mtime)
        expect(count_hashes { clean }).to eq(1)
      end

      it 'is not used when the entry names another algorithm or device' do
        cache_manager.fetch(path('a'))['algorithm'] = 'SHA-256'
        cache_manager.fetch(path('b'))['device'] += 1
        expect(count_hashes { clean }).to eq(2)
      end

      it 'is not used when the entry is a bare string or has no hash' do
        cache_manager.store(path('a'), Digest::SHA512.hexdigest('one'))
        cache_manager.fetch(path('b')).delete('hash')
        expect(count_hashes { clean }).to eq(2)
      end
    end

    it 'keeps files with different bytes when the cache gives them one hash' do
      write('a', 'one')
      write('b', 'two')
      clean
      cache_manager.fetch(path('b'))['hash'] = cache_manager.fetch(path('a'))['hash']
      expect { clean }.to output(/Kept: /).to_stdout
      expect(Dir.children(folder)).to contain_exactly('a', 'b')
      expect(cache_manager.fetch(path('b'))).to be_nil
    end

    it 'keeps a file that changes after the comparison' do
      write('a', 'same')
      write('b', 'same')
      after_compare { write('b', 'other') }
      expect { clean }.to output(/Kept: /).to_stdout
      expect(File.read(path('b'))).to eq('other')
    end

    it 'keeps a file when the kept copy vanishes after the comparison' do
      write('a', 'same')
      write('b', 'same')
      after_compare { File.unlink(path('a')) }
      expect { clean }.to output(/Cannot compare /).to_stdout
      expect(Dir.children(folder)).to eq(['b'])
    end

    it 'keeps a file when the kept copy is replaced by a link to it' do
      write('a', 'same')
      write('b', 'same')
      after_compare do
        File.unlink(path('a'))
        File.symlink(path('b'), path('a'))
      end
      expect { clean }.to output.to_stdout
      expect(File.read(path('b'))).to eq('same')
    end

    it 'keeps both names of a hard link' do
      write('a', 'same')
      File.link(path('a'), path('b'))
      clean
      expect(Dir.children(folder)).to contain_exactly('a', 'b')
    end

    it 'deletes every name of a duplicate that has two hard links' do
      write('a', 'same')
      write('b', 'same')
      File.link(path('b'), path('c'))
      expect { clean }.to output.to_stdout
      expect(Dir.children(folder)).to eq(['a'])
    end

    it 'handles a folder listed twice, inside another, or through a link' do
      Dir.mkdir(path('real'))
      Dir.mkdir(path('real/inner'))
      write('real/inner/a', 'same')
      File.symlink(path('real'), path('link'))
      clean([path('real'), "#{path('real')}/", path('real/inner'), path('link'), "#{path('link')}/inner"])
      expect(File.read(path('real/inner/a'))).to eq('same')
    end

    it 'cleans a listed folder that is itself a link' do
      Dir.mkdir(path('real'))
      write('real/a', 'same')
      write('real/b', 'same')
      File.symlink(path('real'), path('link'))
      expect { clean([path('link')]) }.to output.to_stdout
      expect(Dir.children(path('real'))).to eq(['a'])
    end

    it 'skips a listed path that is a link to a file' do
      write('a', 'same')
      write('b', 'same')
      File.symlink(path('b'), path('link'))
      clean([path('a'), path('link')])
      expect(Dir.children(folder)).to contain_exactly('a', 'b', 'link')
    end

    it 'reports the same duplicates in a dry run, each of them once' do
      %w[a b c].each { |name| write(name, 'same') }
      expect { clean([folder, folder], dry_run: true) }
        .to output(satisfy { |text| text.scan('Would delete').size == 2 }).to_stdout
      expect(Dir.children(folder).size).to eq(3)
    end

    it 'reports a file that cannot be read, and goes on' do
      %w[a b c].each { |name| write(name, 'same') }
      allow(File).to receive(:open).and_call_original
      allow(File).to receive(:open).with(path('a'), any_args).and_raise(Errno::EACCES, "a\e[2J")
      expect { clean }.to output(/\ASkipped "#{path('a')}": Permission denied\n/).to_stdout
      expect(Dir.children(folder)).to contain_exactly('a', 'b')
    end

    it 'reports a file that vanishes before it is read, and goes on' do
      %w[a b c].each { |name| write(name, 'same') }
      allow(File).to receive(:lstat).and_call_original
      allow(File).to receive(:lstat).with(path('b')).and_raise(Errno::ENOENT)
      expect { clean }.to output(/Skipped "#{path('b')}": No such file/).to_stdout
      expect(Dir.children(folder)).to contain_exactly('a', 'b')
    end

    it 'reports a listed folder that does not exist, and goes on' do
      write('a', 'same')
      write('b', 'same')
      expect { clean([path('none'), "null\0byte", folder]) }
        .to output(/Skipped "#{path('none')}": No such file.*Skipped "null\\u0000byte"/m).to_stdout
      expect(Dir.children(folder)).to eq(['a'])
    end

    it 'escapes control characters in every printed name' do
      name = "x\n\e[31m\u009B"
      write("a#{name}", 'same')
      write("b#{name}", 'same')
      expect { clean(verbose: true) }.to output(
        satisfy { |text| text.scan('x\n\e[31m\u009B').size == 5 && !text.match?(/[\e\u009B]/) }
      ).to_stdout
    end

    it 'handles names that are not valid text' do
      write("a\xFF".b, 'same')
      write("b\xFF".b, 'same')
      expect { clean }.to output(/\\xFF/).to_stdout
      expect(Dir.children(folder).size).to eq(1)
      expect(CacheManager.new(cache_file).cache.size).to eq(1)
    end

    it 'escapes invisible and direction-changing characters' do
      write("a\u202Eb\u200B", 'same')
      write("b\u202Eb\u200B", 'same')
      expect { clean }.to output(
        satisfy { |text| text.match?(/\\u\{?202E\}?b\\u\{?200B/) && !text.match?(/\p{Cf}/) }
      ).to_stdout
    end

    it 'keeps a file that was replaced between two visits to it' do
      write('a', 'same')
      visits = Enumerator.new do |folders|
        folders << folder
        write('new', 'same')
        File.rename(path('new'), path('a'))
        folders << folder
      end
      expect { clean(visits) }.to output(/are the same file$/).to_stdout
      expect(Dir.children(folder)).to eq(['a'])
    end

    it 'deletes before it prints' do
      write('a', 'same')
      write('b', 'same')
      printed = nil
      allow(File).to receive(:unlink).and_call_original
      allow(File).to receive(:unlink).with(path('b')).and_wrap_original do |original, file|
        printed = $stdout.string.dup
        original.call(file)
      end
      expect { clean }.to output(/Deleted/).to_stdout
      expect(printed).to eq('')
    end

    it 'does not cache the hash of a file that changes while it is read' do
      write('a', 'same')
      allow(RegularFile).to receive(:each_chunk).and_wrap_original do |original, io, &block|
        original.call(io, &block)
        write('a', 'longer')
      end
      cleaner.file_hash(path('a'))
      expect(cache_manager.fetch(path('a'))).to be_nil
    end

    describe 'folders that cannot be read' do
      before do
        Dir.mkdir(path('bad'))
        Dir.mkdir(path('good'))
        write('good/a', 'same')
        write('good/b', 'same')
      end

      def expect_report(directories, message)
        expect { clean(directories) }
          .to output(satisfy { |text| text.scan('Skipped').size == 1 && text.include?(message) }).to_stdout
        expect(Dir.children(path('good'))).to eq(['a'])
      end

      # Find passes over the first error without a word, and raises the second.
      [Errno::EACCES, Errno::EIO].each do |error|
        it "reports #{error}, and goes on" do
          [:children, :each_child].each do |reader|
            allow(Dir).to receive(reader).and_call_original
            allow(Dir).to receive(reader).with(path('bad'), any_args).and_raise(error)
          end
          expect_report([folder], %(Skipped "#{path('bad')}": #{error.new.message}))
          # The clean-up of the spec reads the folder too.
          [:children, :each_child].each { |reader| allow(Dir).to receive(reader).and_call_original }
        end
      end

      it 'reports a listed folder that is a broken link, and goes on' do
        File.symlink(path('none'), path("li\e[31mnk"))
        expect_report([path("li\e[31mnk"), path('good')], %q(li\e[31mnk": No such file))
      end

      it 'gives the real reason for a listed link that leads to itself' do
        File.symlink(path('loop'), path('loop'))
        expect_report([path('loop'), path('good')], Errno::ELOOP.new.message)
      end

      it 'reports a listed folder that vanishes, and goes on' do
        allow(Find).to receive(:find).and_call_original
        allow(Find).to receive(:find).with(path('bad')).and_raise(Errno::ENOENT)
        expect_report([path('bad'), path('good')], %(Skipped "#{path('bad')}": No such file))
      end
    end

    describe 'copies on two devices' do
      before do
        write('a', 'same')
        FileUtils.cp(write('b', 'same'), path('a'), preserve: true)
      end

      # Shows b as a file on another device.
      def move_to_other_device(ctime: nil)
        inode = File.stat(path('b')).ino
        allow(RegularFile::Details).to receive(:from).and_wrap_original do |original, stat|
          details = original.call(stat)
          next details unless stat.ino == inode

          details.device += 1
          details.ctime_ns = original.call(ctime).ctime_ns if ctime
          details
        end
      end

      it 'are kept when both times are equal, as for one file on two mounts' do
        move_to_other_device(ctime: File.stat(path('a')))
        expect { clean }.to output(/\AKept: .* may be the same file through two mounts\n\z/).to_stdout
        expect(Dir.children(folder)).to contain_exactly('a', 'b')
        expect(count_hashes { expect { clean }.to output.to_stdout }).to eq(0)
      end

      it 'are deleted when only the modification time is equal' do
        expect(File.mtime(path('a'))).to eq(File.mtime(path('b')))
        move_to_other_device
        expect { clean }.to output(/Deleted/).to_stdout
        expect(Dir.children(folder)).to eq(['a'])
      end
    end
  end
end
