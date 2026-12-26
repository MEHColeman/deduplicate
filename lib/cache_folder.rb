require 'fileutils'
require_relative 'printable'

# Finds and prepares the private folder that holds the cache.
class CacheFolder
  class Refused < StandardError; end

  FILE_NAME = 'hash_cache.json'
  LOCK_NAME = 'lock'
  LOCK_FLAGS = File::RDWR | File::CREAT | File::NOFOLLOW
  PRIVATE_MODE = 0o700
  WRITABLE_BY_OTHERS = 0o022

  # Holds the lock while the block runs, and gives it the path of the cache.
  def self.with_lock(&block)
    new(File.join(base_folder, 'deduplicate')).with_lock(&block)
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

  # Two runs at once could each delete the copy that the other one keeps.
  def with_lock
    lock = take_lock
    yield File.join(@folder, FILE_NAME)
  ensure
    lock&.close
  end

  private

  def take_lock
    prepare
    lock = File.open(File.join(@folder, LOCK_NAME), LOCK_FLAGS, 0o600)
    return lock if lock.flock(File::LOCK_EX | File::LOCK_NB)

    lock.close
    raise Refused, 'Another run is in progress. Start this one again when it has ended.'
  rescue SystemCallError => e
    refuse(Printable.reason(e))
  end

  def prepare
    create
    check
    File.chmod(PRIVATE_MODE, @folder)
  end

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
