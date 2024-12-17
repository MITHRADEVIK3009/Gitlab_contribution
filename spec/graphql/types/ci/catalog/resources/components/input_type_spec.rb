# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Types::Ci::Catalog::Resources::Components::InputType, feature_category: :pipeline_composition do
  let(:release) { create(:release, description: '**bold**') }

  specify { expect(described_class.graphql_name).to eq('CiCatalogResourceComponentInput') }

  it 'exposes the expected fields' do
    expected_fields = %i[
      default
      description
      descriptionHtml
      name
      regex
      required
      type
    ]

    expect(described_class).to have_graphql_fields(*expected_fields)
  end

  it 'renders markdown to HTML' do
    expect(release.description_html).to include('<strong data-sourcepos="1:1-1:8">bold</strong>')
  end
end
