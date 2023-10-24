# frozen_string_literal: true

require "spec_helper"

RSpec.describe RemoteDevelopment::Workspaces::Create::ProjectClonerComponentInjector, feature_category: :remote_development do
  include_context 'with remote development shared fixtures'

  let_it_be(:group) { create(:group, name: "test-group") }
  let_it_be(:project) do
    create(:project, :in_group, :repository, path: "test-project", namespace: group)
  end

  let(:input_processed_devfile_name) { 'example.tools-injected-devfile.yaml' }
  let(:input_processed_devfile) { YAML.safe_load(read_devfile(input_processed_devfile_name)).to_h }
  let(:expected_processed_devfile_name) { 'example.project-cloner-injected-devfile.yaml' }
  let(:expected_processed_devfile) { YAML.safe_load(read_devfile(expected_processed_devfile_name)).to_h }
  let(:component_name) { "gl-cloner-injector" }
  let(:other_registry_image_name) { 'other.registry.com/alpine/git' }
  let(:value) do
    {
      params: {
        project: project
      },
      processed_devfile: input_processed_devfile,
      volume_mounts: {
        data_volume: {
          path: "/projects"
        }
      }
    }
  end

  subject(:returned_value) do
    described_class.inject(value)
  end

  it "injects the project cloner component" do
    expect(returned_value[:processed_devfile]).to eq(expected_processed_devfile)
  end

  context 'when the project_cloner_image setting is configured' do
    before do
      Settings.remote_development.project_cloner_image = other_registry_image_name
    end

    it 'injects the specified image instead of the default' do
      components = returned_value.dig(:processed_devfile, "components")
      editor_injector_component = components.find { |component| component.fetch("name") == component_name }

      expect(editor_injector_component.dig('container', 'image')).to eq("#{other_registry_image_name}:2.36.3")
    end
  end
end
