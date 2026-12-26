require 'rspec'
require 'fileutils'
require 'tmpdir'
require_relative '../lib/regular_file'

RSpec.describe RegularFile do
  let(:folder) { Dir.mktmpdir }
  let(:path) { File.join(folder, 'file') }

  after { FileUtils.remove_entry(folder) }

  describe '.open' do
    it 'refuses a link' do
      File.write("#{path}-target", 'text')
      File.symlink("#{path}-target", path)
      expect { |block| RegularFile.open(path, &block) }.to raise_error(Errno::ELOOP)
    end

    # A blocking open of a pipe would hang the spec, so it is stopped first.
    it 'refuses a pipe, and does not wait for a writer' do
      File.mkfifo(path)
      allow(File).to receive(:open).and_wrap_original do |original, file, flags, &block|
        raise 'this open would wait for ever' if (flags & File::NONBLOCK).zero?

        original.call(file, flags, &block)
      end
      expect { RegularFile.open(path) { nil } }.to raise_error(IOError, 'not a regular file')
    end
  end
end
