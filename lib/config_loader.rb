require 'yaml'
require_relative 'printable'

class ConfigLoader
  def self.load_directories_from_yaml(yaml_file)
    refuse("YAML file not found: #{Printable.name(yaml_file)}") unless File.exist?(yaml_file)

    directories = directories_in(parse(yaml_file))
    refuse("YAML file must contain a 'directories' key with a non-empty array.") unless directories
    refuse("Every entry under 'directories' must be a string. Put quotes around it.") unless directories.all?(String)

    directories
  end

  def self.parse(yaml_file)
    text = File.read(yaml_file, mode: 'r:bom|utf-8')
    YAML.safe_load(text, permitted_classes: [], aliases: false)
  rescue StandardError => e
    refuse("Failed to parse YAML file: #{Printable.reason(e)}")
  end
  private_class_method :parse

  def self.directories_in(data)
    directories = data['directories'] if data.is_a?(Hash)
    directories if directories.is_a?(Array) && !directories.empty?
  end
  private_class_method :directories_in

  def self.refuse(message)
    puts message
    exit 1
  end
  private_class_method :refuse
end
