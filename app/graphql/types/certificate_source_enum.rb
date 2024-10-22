module Types
  class CertificateSourceEnum < BaseEnum
    graphql_name 'CertificateSource'
    description 'Source from which a certificate originates.'

    value 'USER_PROVIDED', description: 'The certificate is provided by the user.'
    value 'GITLAB_PROVIDED', description: 'The certificate is provided by GitLab.'
  end
end
