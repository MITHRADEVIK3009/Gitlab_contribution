# frozen_string_literal: true

module Gitlab
  module Ci
    module Build
      class Rules
        class Rule
          class Clause
            class NotExists < Clause
              # The maximum number of patterned glob comparisons that will be
              # performed before the rule assumes that it has a match
              MAX_PATTERN_COMPARISONS = 10_000

              WILDCARD_NESTED_PATTERN = "**/*"

              def initialize(globs)
                @globs = Array(globs)
                @top_level_only = @globs.all? { |glob| top_level_glob?(glob) }
              end

              def satisfied_by?(_pipeline, context)
                paths = worktree_paths(context)
                exact_globs, extension_globs, pattern_globs = separate_globs(context)

                no_exact_matches?(paths, exact_globs) &&
                  no_matching_extension?(paths, extension_globs) &&
                  no_pattern_matches?(paths, pattern_globs)
              end

              private

              def separate_globs(context)
                expanded_globs = expand_globs(context)

                grouped = expanded_globs.group_by { |glob| glob_type(glob) }
                grouped.values_at(:exact, :extension, :pattern).map { |globs| Array(globs) }
              end

              def expand_globs(context)
                @globs.map do |glob|
                  ExpandVariables.expand_existing(glob, -> { context.variables_hash })
                end
              end

              def worktree_paths(context)
                return [] unless context.project

                if @top_level_only
                  context.top_level_worktree_paths
                else
                  context.all_worktree_paths
                end
              end

              def glob_type(glob)
                if exact_glob?(glob)
                  :exact
                elsif extension_glob?(glob)
                  :extension
                else
                  :pattern
                end
              end

              def no_exact_matches?(paths, exact_globs)
                exact_globs.none? do |glob|
                  paths.bsearch { |path| glob <=> path }
                end
              end

              def no_matching_extension?(paths, extension_globs)
                return true if extension_globs.empty?

                extensions = extension_globs.map { |glob| without_wildcard_nested_pattern(glob) }

                paths.none? do |path|
                  path.end_with?(*extensions)
                end
              end

              def no_pattern_matches?(paths, pattern_globs)
                comparisons = 0
                outer_loop_break = false
                result = true
                pattern_globs.each do |glob|
                  break if outer_loop_break

                  # Exit the outer loop if the flag is set

                  paths.each do |path|
                    comparisons += 1
                    if comparisons > MAX_PATTERN_COMPARISONS
                      outer_loop_break = true
                      result = true
                      break
                    elsif pattern_match?(glob, path)
                      outer_loop_break = true
                      result = false
                      break
                    end
                  end
                end

                result
              end

              def pattern_match?(glob, path)
                File.fnmatch?(glob, path, File::FNM_PATHNAME | File::FNM_DOTMATCH | File::FNM_EXTGLOB)
              end

              # matches glob patterns that only match files in the top level directory
              def top_level_glob?(glob)
                glob.exclude?('/') && glob.exclude?('**')
              end

              # matches glob patterns that have no metacharacters for File#fnmatch?
              def exact_glob?(glob)
                glob.exclude?('*') && glob.exclude?('?') && glob.exclude?('[') && glob.exclude?('{')
              end

              # matches glob patterns like **/*.js or **/*.so.1 to optimize with path.end_with?('.js')
              def extension_glob?(glob)
                without_nested = without_wildcard_nested_pattern(glob)

                without_nested.start_with?('.') && without_nested.exclude?('/') && exact_glob?(without_nested)
              end

              def without_wildcard_nested_pattern(glob)
                glob.delete_prefix(WILDCARD_NESTED_PATTERN)
              end
            end
          end
        end
      end
    end
  end
end
