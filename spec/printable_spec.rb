require 'rspec'
require 'open3'
require 'rbconfig'
require_relative '../lib/printable'

RSpec.describe Printable do
  let(:program) do
    "# encoding: utf-8\n" \
      'puts Printable.name("a\\u202E\\e\\u00E9"), Printable.name("x\\xFF\\u200B"), Printable.name("y\\xFF".b)'
  end

  %w[C C.UTF-8].each do |locale|
    it "escapes names in the locale #{locale}" do
      library = File.expand_path('../lib/printable', __dir__)
      output, status = Open3.capture2e({ 'LC_ALL' => locale }, RbConfig.ruby, '-r', library, '-e', program)
      expect(status).to be_success, output
      output.force_encoding(Encoding::UTF_8)
      expect(output).to match(/\A"a\\u\{?202E\}?\\e(\u00E9|\\u00E9)"\n"x\\xFF\\u\{?200B\}?"\n"y\\xFF"\n\z/)
    end
  end

  it 'escapes a name in a locale that is not UTF-8' do
    library = File.expand_path('../lib/printable', __dir__)
    program = 'puts Printable.name([122, 233].pack("C*").force_encoding("ISO-8859-1"))'
    output, status = Open3.capture2e(RbConfig.ruby, '-E', 'ISO-8859-1', '-r', library, '-e', program)
    expect(status).to be_success, output
    expect(output).to eq(%("z\\xE9"\n))
  end
end
