require 'digest'
require 'fileutils'
require 'find'
require 'set'
require_relative 'printable'
require_relative 'regular_file'

class DuplicateFileCleaner
  ALGORITHM = 'SHA-512'
  READ_ERRORS = [SystemCallError, IOError].freeze

  def initialize(cache_manager)
    @cache_manager = cache_manager
    forget_files
  end

  def process_duplicates(directories, dry_run, verbose)
    forget_files
    directories.each do |directory|
      each_path(directory) { |path| process_file(path, dry_run, verbose) }
    end
  ensure
    @cache_manager.save_cache
  end

  def file_hash(file_path)
    details = RegularFile.details(file_path)
    cached_hash(file_path, details) || read_hash(file_path)
  end

  private

  def forget_files
    @file_count = 0
    @kept_ids = Set.new
    @known_sizes = Set.new
    @first_of_size = {}
    @kept_by_hash = Hash.new { |hashes, hash| hashes[hash] = [] }
    @reported_paths = Set.new
  end

  # The real path makes Find walk a listed folder that is itself a link, and
  # gives one name to a folder that is listed under two spellings.
  def each_path(directory, &block)
    root = real_root(directory)
    Find.find(root, &block) if root
  end

  # A name with a null byte raises ArgumentError.
  def real_root(directory)
    root = File.directory?(directory) ? File.realpath(directory) : directory
    File.lstat(root)
    root
  rescue SystemCallError, ArgumentError => e
    report_skipped(directory, e)
    nil
  end

  def process_file(path, dry_run, verbose)
    details = RegularFile.details(path)
    return unless details

    print_status(path) if verbose
    return if @kept_ids.include?(details.id) || @reported_paths.include?(path)
    return keep_first_of_size(path, details) if @known_sizes.add?(details.size)

    hash_first_of_size(details.size)
    keep_or_remove(path, details, dry_run)
  rescue *READ_ERRORS => e
    report_skipped(path, e)
  end

  def keep_first_of_size(path, details)
    @kept_ids << details.id
    @first_of_size[details.size] = path
  end

  # The first file of a size needs a hash only once a second one turns up.
  def hash_first_of_size(size)
    path = @first_of_size.delete(size)
    @kept_by_hash[file_hash(path)] << path if path
  rescue *READ_ERRORS => e
    report_skipped(path, e)
  end

  def keep_or_remove(path, details, dry_run)
    hash = file_hash(path)
    original = @kept_by_hash[hash].find { |kept_path| copy?(path, kept_path) }
    return remove_duplicate(path, original, dry_run) if original

    @kept_ids << details.id
    @kept_by_hash[hash] << path
  end

  def copy?(path, kept_path)
    return true if same_bytes?(path, kept_path)

    puts "Kept: #{Printable.name(path)} is not a copy of #{Printable.name(kept_path)}"
    forget_hashes(path, kept_path)
    false
  rescue *READ_ERRORS => e
    puts "Cannot compare #{Printable.name(path)} with #{Printable.name(kept_path)}: #{Printable.reason(e)}"
    false
  end

  # The details are read again after the comparison, so that a file swapped or
  # changed in the meantime is not taken for the one that was compared.
  def same_bytes?(path, kept_path)
    RegularFile.open(path) do |file, details|
      RegularFile.open(kept_path) do |kept_file, kept_details|
        details.id != kept_details.id &&
          FileUtils.compare_stream(file, kept_file) &&
          RegularFile.details(kept_path) == kept_details &&
          RegularFile.details(path) == details
      end
    end
  end

  # Equal hashes with different bytes mean that a cache entry is wrong.
  def forget_hashes(*paths)
    paths.each { |path| @cache_manager.delete(path) }
  end

  # Nothing is printed before the delete, because slow output would widen the
  # gap between the comparison and the delete.
  def remove_duplicate(path, original, dry_run)
    File.unlink(path) unless dry_run
    puts "Duplicate found: #{Printable.name(path)} (original: #{Printable.name(original)})"
    if dry_run
      @reported_paths << path
      puts "  Dry run: Would delete #{Printable.name(path)}"
    else
      @cache_manager.delete(path)
      puts "  Deleted: #{Printable.name(path)}"
    end
  end

  def cached_hash(path, details)
    entry = @cache_manager.fetch(path)
    return unless details && entry.is_a?(Hash)

    hash = entry['hash']
    hash if hash.is_a?(String) && entry == cache_entry(details, hash)
  end

  def read_hash(path)
    RegularFile.open(path) do |file, details|
      digest = Digest::SHA512.new
      RegularFile.each_chunk(file) { |chunk| digest << chunk }
      hash = digest.hexdigest
      # A file that changed while it was read has no hash worth keeping.
      unchanged = RegularFile::Details.from(file.stat) == details
      @cache_manager.store(path, cache_entry(details, hash)) if unchanged
      hash
    end
  end

  def cache_entry(details, hash)
    {
      'algorithm' => ALGORITHM,
      'size' => details.size,
      'mtime_ns' => details.mtime_ns,
      'inode' => details.inode,
      'device' => details.device,
      'hash' => hash
    }
  end

  def report_skipped(path, error)
    puts "Skipped #{Printable.name(path)}: #{Printable.reason(error)}"
  end

  def print_status(path)
    @file_count += 1
    print "Processing file #{@file_count}: #{Printable.name(path)}\r"
    $stdout.flush
  end
end
