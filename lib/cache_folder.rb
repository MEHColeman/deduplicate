require 'fileutils'
require_relative 'printable'

# Finds and prepares the private folder that holds the cache.
class CacheFolder
  class Refused < StandardError; end

  FILE_NAME = 'hash_cache.json'
  PRIVATE_MODE = 0o700
  WRITABLE_BY_OTHERS = 0o022

  def self.cache_file
    new(File.join(base_folder, 'deduplicate')).cache_file
  end

  # A relative XDG_CACHE_HOME is ignored, as the XDG standard asks. It would
  # put the cache in whatever folder the tool is started from.
  def self.base_folder
    configured = ENV['XDG_CACHE_HOME'].to_s
    configured.start_with?('/') ? configured : File.join(Dir.home, '.cache')
  rescue ArgumentError
    raise Refused, 'Cannot find the home folder for the cache.'
  end
  private_class_method :base_folder

  def initialize(folder)
    @folder = folder
  end

  def cache_file
    create
    check
    File.chmod(PRIVATE_MODE, @folder)
    File.join(@folder, FILE_NAME)
  rescue SystemCallError => e
    refuse(Printable.reason(e))
  end

  private

  def create
    FileUtils.mkdir_p(File.dirname(@folder), mode: PRIVATE_MODE)
    Dir.mkdir(@folder, PRIVATE_MODE)
  rescue Errno::EEXIST
    # The check that follows decides whether the existing folder is safe.
  end

  def check
    stat = File.lstat(@folder)
    refuse('it is a symbolic link') if stat.symlink?
    refuse('it is not a folder') unless stat.directory?
    refuse('another user owns it') unless stat.owned?
    refuse('group or others can write to it') if (stat.mode & WRITABLE_BY_OTHERS).positive?
  end

  def refuse(reason)
    raise Refused, "Cannot use the cache folder #{Printable.name(@folder)}: #{reason}"
  end
end
