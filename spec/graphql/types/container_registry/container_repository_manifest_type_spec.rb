# frozen_string_literal: true

require 'spec_helper'

RSpec.describe GitlabSchema.types['ContainerRepositoryManifestType'], feature_category: :container_registry do
  fields = %i[digest media_type references]

  it { expect(described_class.graphql_name).to eq('ContainerRepositoryManifestType') }

  it { expect(described_class.description).to eq('Details of a container repository\'s specific image') }

  it { expect(described_class).to require_graphql_authorizations(:read_container_image) }

  it { expect(described_class).to have_graphql_fields(fields) }
end
