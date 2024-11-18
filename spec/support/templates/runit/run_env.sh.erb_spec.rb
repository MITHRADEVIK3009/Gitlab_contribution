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
    it 'contains RAILS_ENV' do
      expect(output).to include("export RAILS_ENV='development'")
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
    let(:yaml) { { 'env' => { 'RAILS_ENV' => 'test' } } }

    it 'overrides RAILS_ENV' do
      expect(output).to include("export RAILS_ENV='test'")
      expect(output).not_to include("export RAILS_ENV='development'")
    end
  end
end
