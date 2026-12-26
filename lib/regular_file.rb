# Reads regular files only. Links are never followed.
module RegularFile
  Details = Struct.new(:size, :mtime_ns, :inode, :device) do
    def self.from(stat)
      mtime = stat.mtime
      new(stat.size, mtime.to_i * 1_000_000_000 + mtime.nsec, stat.ino, stat.dev)
    end

    def id
      [device, inode]
    end
  end

  READ_CHUNK = 1024 * 1024

  # NONBLOCK stops the open from hanging if the file was swapped for a pipe.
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
