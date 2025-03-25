# frozen_string_literal: true

module Types
  class CertificateSourceEnum < BaseEnum # rubocop:disable Gitlab/BoundedContexts
    graphql_name 'CertificateSource'
    description 'Source from which a certificate originates.'

    value 'USER_PROVIDED', description: 'Certificate is provided by the user.'
    value 'GITLAB_PROVIDED', description: 'Certificate is provided by GitLab.'
  end
end
