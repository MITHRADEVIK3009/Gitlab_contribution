# frozen_string_literal: true

require 'spec_helper'

RSpec.describe GitlabSchema.types['ContainerRepositoryConfigType'], feature_category: :container_registry do
  fields = %i[architecture digest media_type os]

  it { expect(described_class.graphql_name).to eq('ContainerRepositoryConfigType') }

  it { expect(described_class.description).to eq('Details of a container repository\'s specific image') }

  it { expect(described_class).to require_graphql_authorizations(:read_container_image) }

  it { expect(described_class).to have_graphql_fields(fields) }
end
