# frozen_string_literal: true

# On macOS (Darwin), Ruby's File.expand_path strips default-ignorable Unicode
# codepoints (such as U+200C ZWNJ, U+202C, U+202D) from filenames, causing
# Jekyll::PathManager.sanitized_path to return a non-existent path for Persian
# posts whose filenames contain ZWNJ or directional marks.
# GitHub Pages builds on Linux in --safe mode (ignoring _plugins/), where
# File.expand_path preserves those characters natively.
if RUBY_PLATFORM.include?("darwin")
  module Jekyll
    class PathManager
      class << self
        alias_method :orig_sanitize_and_join, :sanitize_and_join

        def sanitize_and_join(base_directory, questionable_path)
          result = orig_sanitize_and_join(base_directory, questionable_path)
          return result if File.exist?(result)

          raw_segments = questionable_path.to_s.split("/")
          return result if raw_segments.include?("..")

          candidate = if questionable_path.start_with?(slashed_dir_cache(base_directory))
                        questionable_path
                      else
                        clean_rel = questionable_path.sub(%r!\A/+!, "")
                        File.join(base_directory, clean_rel)
                      end

          File.exist?(candidate) ? candidate : result
        end
      end
    end
  end
end
