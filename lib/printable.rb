# File names can hold control characters, which a terminal would act on, and
# characters that are invisible or change the direction of the text.
module Printable
  # String#inspect leaves format characters as they are. Reading every name as
  # UTF-8 keeps its result safe to search in any locale.
  def self.name(text)
    text.to_s.dup.force_encoding(Encoding::UTF_8).inspect
        .gsub(/\p{Cf}/u) { |char| format('\u{%X}', char.ord) }
  end

  # The message of a SystemCallError holds the raw file name, so it is rebuilt
  # from the error number.
  def self.reason(error)
    return SystemCallError.new(error.errno).message if error.is_a?(SystemCallError)

    name(error.message)
  end
end
