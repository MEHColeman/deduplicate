# File names can hold control characters, which a terminal would act on.
module Printable
  def self.name(text)
    text.to_s.inspect
  end

  # The message of a SystemCallError holds the raw file name, so it is rebuilt
  # from the error number.
  def self.reason(error)
    return SystemCallError.new(error.errno).message if error.is_a?(SystemCallError)

    name(error.message)
  end
end
