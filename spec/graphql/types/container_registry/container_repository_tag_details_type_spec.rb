# frozen_string_literal: true

require 'spec_helper'

RSpec.describe GitlabSchema.types['ContainerRepositoryTagDetailsType'], feature_category: :container_registry do
  fields = %i[image name published_at repository updated_at]

  it { expect(described_class.graphql_name).to eq('ContainerRepositoryTagDetailsType') }

  it { expect(described_class.description).to eq('Details of a container repository\'s specific image') }

  it { expect(described_class).to require_graphql_authorizations(:read_container_image) }

  it { expect(described_class).to have_graphql_fields(fields) }
end
