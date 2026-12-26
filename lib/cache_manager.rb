require 'json'
require 'tempfile'
require_relative 'printable'

class CacheManager
  attr_reader :cache

  def initialize(cache_file, save_interval = 100)
    @cache_file = cache_file
    @save_interval = save_interval
    @cache = load_cache
    @unsaved_count = 0
  end

  def load_cache
    return {} unless File.file?(@cache_file)

    text = File.binread(@cache_file).force_encoding(Encoding::UTF_8)
    # JSON.parse accepts bytes that are not UTF-8, but they cannot be saved.
    return {} unless text.valid_encoding?

    data = JSON.parse(text)
    data.is_a?(Hash) ? data : {}
  rescue JSON::JSONError, EncodingError, SystemCallError
    {}
  end

  # The rename keeps the old cache whole if the run is stopped while writing.
  # Tempfile creates the file with mode 0600.
  def save_cache
    @unsaved_count = 0
    text = JSON.pretty_generate(@cache)
    Tempfile.create('hash_cache', File.dirname(@cache_file)) do |file|
      file.write(text)
      file.close
      File.rename(file.path, @cache_file)
    end
  rescue JSON::JSONError, EncodingError, SystemCallError => e
    puts "Cannot save the cache #{Printable.name(@cache_file)}: #{Printable.reason(e)}"
  end

  def store(key, value)
    @cache[json_key(key)] = value
    @unsaved_count += 1
    save_cache if @unsaved_count >= save_threshold
  end

  def fetch(key)
    @cache[json_key(key)]
  end

  def delete(key)
    @cache.delete(json_key(key))
  end

  private

  # Each save writes the whole cache, so a large cache is saved less often.
  def save_threshold
    [@save_interval, @cache.size / 10].max
  end

  # JSON holds only valid UTF-8, but a file name can hold any bytes.
  def json_key(key)
    text = key.dup.force_encoding(Encoding::UTF_8)
    text.valid_encoding? ? text : text.inspect.encode(Encoding::UTF_8)
  end
end
