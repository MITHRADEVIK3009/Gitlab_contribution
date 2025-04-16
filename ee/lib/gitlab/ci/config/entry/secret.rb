# frozen_string_literal: true

module Gitlab
  module Ci
    class Config
      module Entry
        ##
        # Entry that represents a secret definition.
        #
        class Secret < ::Gitlab::Config::Entry::Node
          include ::Gitlab::Config::Entry::Configurable
          include ::Gitlab::Config::Entry::Attributable

          ALLOWED_KEYS = %i[vault file azure_key_vault gcp_secret_manager akeyless gitlab_secrets_manager
            aws_secrets_manager token].freeze
          SUPPORTED_PROVIDERS = %i[vault azure_key_vault gcp_secret_manager akeyless gitlab_secrets_manager
            aws_secrets_manager].freeze
          REQUIRES_TOKEN = %i[gcp_secret_manager aws_secrets_manager].freeze

          attributes ALLOWED_KEYS

          entry :vault, Entry::Vault::Secret, description: 'Vault secrets engine configuration'
          entry :file, ::Gitlab::Config::Entry::Boolean, description: 'Should the created variable be of file type'
          entry :azure_key_vault, Entry::AzureKeyVault::Secret, description: 'Azure Key Vault configuration'
          entry :gcp_secret_manager, Entry::GcpSecretManager::Secret, description: 'GCP Secrets Manager configuration'
          entry :akeyless, Entry::Akeyless::Secret, description: 'Akeyless Key Vault configuration'
          entry :aws_secrets_manager, Entry::AwsSecretsManager::Secret, description: 'AWS Secrets Manager configuration'
          entry :gitlab_secrets_manager, Entry::GitlabSecretsManager::Secret,
            description: 'Gitlab Secrets Manager configuration'

          validations do
            validates :config, allowed_keys: ALLOWED_KEYS, only_one_of_keys: SUPPORTED_PROVIDERS
            validates :token, type: String, allow_nil: true
            validates :token, presence: {
              if: ->(node) {
                node.config.is_a?(Hash) && REQUIRES_TOKEN.any? { |provider| node.config[provider].present? }
              },
              message: 'is required for this secrets provider'
            }
          end

          def value
            {
              vault: vault_value,
              gitlab_secrets_manager: gitlab_secrets_manager_value,
              gcp_secret_manager: gcp_secret_manager_value,
              azure_key_vault: azure_key_vault_value,
              akeyless: akeyless_value,
              aws_secrets_manager: aws_secrets_manager_value,
              file: file_value,
              token: token
            }.compact
          end
        end
      end
    end
  end
end
