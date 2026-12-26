require 'rspec'
require 'fileutils'
require_relative '../lib/config_loader'

RSpec.describe ConfigLoader do
  let(:yaml_file) { 'test_config.yaml' }

  after do
    File.delete(yaml_file) if File.exist?(yaml_file)
  end

  it 'loads directories from a valid YAML file' do
    File.write(yaml_file, { 'directories' => ['/path/to/dir'] }.to_yaml)
    directories = ConfigLoader.load_directories_from_yaml(yaml_file)
    expect(directories).to eq(['/path/to/dir'])
  end

  it 'raises an error for an invalid YAML file' do
    File.write(yaml_file, 'invalid: [this is not valid YAML')
    expect { ConfigLoader.load_directories_from_yaml(yaml_file) }.to raise_error(SystemExit)
  end

  it 'raises an error for missing directories key' do
    File.write(yaml_file, { 'invalid_key' => [] }.to_yaml)
    expect { ConfigLoader.load_directories_from_yaml(yaml_file) }.to raise_error(SystemExit)
  end

  {
    'a list at the root' => "- /path\n",
    'an empty file' => '',
    'an empty list' => "directories: []\n",
    'a single string' => "directories: /path\n",
    'a number in the list' => "directories: [/path, 5]\n",
    'a list in the list' => "directories: [[/path]]\n",
    'nothing but a null in the list' => "directories: [null]\n",
    'a Ruby object' => "directories: [!ruby/object:Object {}]\n",
    'a symbol' => "directories: [:path]\n",
    'an alias' => "other: &a [/path]\ndirectories: *a\n"
  }.each do |name, text|
    it "refuses #{name} with a message" do
      File.write(yaml_file, text)
      expect do
        expect { ConfigLoader.load_directories_from_yaml(yaml_file) }
          .to raise_error(SystemExit) { |error| expect(error.status).to eq(1) }
      end.to output(/\A(YAML file must|Every entry|Failed to parse).+\n\z/).to_stdout
    end
  end

  it 'escapes the name of a missing file' do
    expect do
      expect { ConfigLoader.load_directories_from_yaml("no\e[2J") }.to raise_error(SystemExit)
    end.to output(%(YAML file not found: "no\\e[2J"\n)).to_stdout
  end

  it 'prints nothing for a valid file' do
    File.write(yaml_file, "directories: [/path]\n")
    expect { ConfigLoader.load_directories_from_yaml(yaml_file) }.not_to output.to_stdout
  end
end
