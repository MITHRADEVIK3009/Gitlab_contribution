# frozen_string_literal: true

module Types
  # rubocop:disable Gitlab/BoundedContexts -- This type is used by multiple contexts
  class CertificateSourceEnum < BaseEnum
    graphql_name 'CertificateSource'
    description 'Source from which a certificate originates.'

    value 'USER_PROVIDED', description: 'Certificate is provided by the user.'
    value 'GITLAB_PROVIDED', description: 'Certificate is provided by GitLab.'
  end
  # rubocop:enable Gitlab/BoundedContexts
end
