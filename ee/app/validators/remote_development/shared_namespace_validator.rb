# frozen_string_literal: true

module RemoteDevelopment
  class SharedNamespaceValidator < KubernetesResourceNameValidator
    def max_length
      63
    end

    def invalid_chars_err_message
      "must contain only lowercase alphanumeric characters, and '-'"
    end

    def valid_characters_list
      ALPHA_NUMERIC_CHARACTERS + %w[-].to_set
    end
  end
end
