# frozen_string_literal: true

RSpec.describe 'support/templates/runit/run_env.sh.erb' do
  let(:source) { |example| example.example_group.top_level_description }
  let(:yaml) { {} }

  before do
    stub_gdk_yaml(yaml)
  end

  subject(:output) do
    renderer = GDK::Templates::ErbRenderer.new(source)
    YAML.safe_load(renderer.render_to_string, permitted_classes: [Symbol])
  end

  context 'with defaults' do
    it 'contains preset values' do
      expect(output)
        .to include("export RAILS_ENV='development'")
        .and include("export GITLAB_LICENSE_MODE='test'")
        .and include("export CUSTOMER_PORTAL_URL='https://customers.staging.gitlab.com'")
    end
  end

  context 'with extra variables set' do
    let(:yaml) { { 'env' => { 'ACTION_CABLE_IN_APP' => 'false' } } }

    it 'contains RAILS_ENV' do
      expect(output).to include("export RAILS_ENV='development'")
      expect(output).to include("export ACTION_CABLE_IN_APP='false'")
    end
  end

  context 'with variables override' do
    let(:yaml) do
      {
        'env' => {
          'RAILS_ENV' => 'test',
          'GITLAB_LICENSE_MODE' => 'production'
        }
      }
    end

    it 'overrides RAILS_ENV', :aggregate_failures do
      expect(output)
        .to include("export RAILS_ENV='test'")
        .and include("export GITLAB_LICENSE_MODE='production'")
      expect(output).not_to include("export RAILS_ENV='development'")
      expect(output).not_to include("export GITLAB_LICENSE_MODE='test'")
    end
  end
end
