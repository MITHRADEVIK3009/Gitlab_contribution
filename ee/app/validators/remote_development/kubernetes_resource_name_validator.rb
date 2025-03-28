# frozen_string_literal: true

module RemoteDevelopment
  class KubernetesResourceNameValidator < ActiveModel::EachValidator
    ALPHA_NUMERIC_CHARACTERS = ('a'..'z').to_set + ('0'..'9').to_set

    def max_length
      raise NotImplementedError
    end

    def invalid_chars_err_message
      "must contain only lowercase alphanumeric characters, '-', and '.'"
    end

    def valid_characters_list
      raise NotImplementedError
    end

    def validate_each(record, attribute, value)
      unless value.is_a?(String)
        record.errors.add(attribute, _("must be a string"))
        return
      end

      return if value.empty?

      record.errors.add(attribute, "must be #{max_length} characters or less") if value.length > max_length
      record.errors.add(attribute, "must start and end with an alphanumeric character") unless valid_start_end?(value)

      return if valid_characters?(value)

      record.errors.add(attribute, invalid_chars_err_message)
    end

    private

    def valid_start_end?(value)
      alphanumeric?(value[0]) && alphanumeric?(value[-1])
    end

    def valid_characters?(value)
      value.chars.all? { |char| valid_characters_list.include?(char) }
    end

    def alphanumeric?(char)
      ALPHA_NUMERIC_CHARACTERS.include?(char)
    end
  end
end
