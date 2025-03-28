# frozen_string_literal: true

module RemoteDevelopment
  class DefaultRuntimeClassValidator < KubernetesResourceNameValidator
    def max_length
      253
    end

    def valid_characters_list
      ALPHA_NUMERIC_CHARACTERS + %w[- .].to_set
    end
  end
end
