require 'rspec'
require_relative '../lib/cache_manager'

RSpec.describe CacheManager do
  let(:cache_file) { 'test_cache.json' }
  let(:cache_manager) { CacheManager.new(cache_file, 2) } # Save interval set to 2 for testing

  after do
    File.delete(cache_file) if File.exist?(cache_file)
  end

  describe '#load_cache' do
    it 'loads an empty cache if the file does not exist' do
      expect(cache_manager.cache).to eq({})
    end

    it 'loads the cache from a file' do
      File.write(cache_file, { 'key' => 'value' }.to_json)
      expect(cache_manager.cache).to eq({ 'key' => 'value' })
    end

    it 'counts a file that is not a JSON object as empty' do
      ['', '{"key": ', '["key"]', '"key"', 'null', "{\"\xFF\": 1}"].each do |text|
        File.binwrite(cache_file, text)
        expect(CacheManager.new(cache_file).cache).to eq({})
      end
    end
  end

  describe '#save_cache' do
    it 'saves the cache to a file' do
      cache_manager.store('key', 'value') # Store ensures the save interval is handled
      cache_manager.save_cache # Explicitly call save_cache to ensure the file is written
      expect(File.exist?(cache_file)).to be true
      expect(JSON.parse(File.read(cache_file))).to eq({ 'key' => 'value' })
    end
  end

  describe 'the saved file' do
    it 'has mode 0600 and replaces the old file in one step' do
      File.write(cache_file, '{}')
      File.chmod(0o644, cache_file)
      old_inode = File.stat(cache_file).ino
      File.open(cache_file) do
        cache_manager.save_cache
        expect(File.stat(cache_file).ino).not_to eq(old_inode)
      end
      expect(File.stat(cache_file).mode & 0o777).to eq(0o600)
      expect(Dir.glob('hash_cache*')).to be_empty
    end

    it 'holds a name that is not valid text' do
      cache_manager.store("bad\xFF".b, 'value')
      cache_manager.save_cache
      expect(CacheManager.new(cache_file).fetch("bad\xFF")).to eq('value')
    end

    it 'is reported when it cannot be written' do
      manager = CacheManager.new('no_such_folder/cache.json')
      expect { manager.save_cache }.to output(/Cannot save the cache "no_such_folder/).to_stdout
    end
  end

  describe '#store' do
    it 'stores a value and saves cache after reaching save interval' do
      cache_manager.store('key1', 'value1')
      expect(File.exist?(cache_file)).to be false

      cache_manager.store('key2', 'value2')
      expect(File.exist?(cache_file)).to be true
      expect(JSON.parse(File.read(cache_file))).to eq({ 'key1' => 'value1', 'key2' => 'value2' })
    end
  end

  describe 'the number of saves' do
    def saves_during
      count = 0
      allow(File).to receive(:rename).and_wrap_original do |original, *paths|
        count += 1
        original.call(*paths)
      end
      yield
      count
    end

    it 'grows more slowly than the cache' do
      saves = saves_during { 200.times { |i| cache_manager.store("key#{i}", 'value') } }
      expect(saves).to be_between(10, 40)
    end

    it 'does not count what an explicit save has written' do
      cache_manager.store('key1', 'value1')
      cache_manager.save_cache
      expect(saves_during { cache_manager.store('key2', 'value2') }).to eq(0)
    end
  end

  describe '#fetch' do
    it 'retrieves a stored value' do
      cache_manager.store('key', 'value')
      expect(cache_manager.fetch('key')).to eq('value')
    end

    it 'returns nil for missing keys' do
      expect(cache_manager.fetch('missing_key')).to be_nil
    end
  end

  describe '#delete' do
    it 'removes a key from the cache' do
      cache_manager.store('key', 'value')
      cache_manager.delete('key')
      expect(cache_manager.fetch('key')).to be_nil
    end
  end
end
