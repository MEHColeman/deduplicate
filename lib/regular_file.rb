# Reads regular files only. Links are never followed.
module RegularFile
  Details = Struct.new(:size, :mtime_ns, :ctime_ns, :inode, :device) do
    def self.from(stat)
      new(stat.size, nanoseconds(stat.mtime), nanoseconds(stat.ctime), stat.ino, stat.dev)
    end

    def self.nanoseconds(time)
      time.to_i * 1_000_000_000 + time.nsec
    end

    def id
      [device, inode]
    end

    # Two mounts can show one file with two device numbers. The system sets the
    # change time itself, so a real copy does not share it with the original.
    def maybe_same_file?(other)
      device != other.device && ctime_ns == other.ctime_ns && mtime_ns == other.mtime_ns
    end
  end

  READ_CHUNK = 1024 * 1024

  # The file can be swapped for a link or a pipe after its details were read.
  # NOFOLLOW refuses the link. NONBLOCK stops the open from hanging on a pipe,
  # which the check in self.open then refuses.
  OPEN_FLAGS = File::RDONLY | File::NOFOLLOW | File::NONBLOCK

  def self.details(path)
    stat = File.lstat(path)
    Details.from(stat) if stat.file?
  end

  def self.open(path)
    File.open(path, OPEN_FLAGS) do |io|
      stat = io.stat
      raise IOError, 'not a regular file' unless stat.file?

      io.binmode
      yield io, Details.from(stat)
    end
  end

  def self.each_chunk(io)
    buffer = String.new
    yield buffer while io.read(READ_CHUNK, buffer)
  end
end
