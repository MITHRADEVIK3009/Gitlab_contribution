# frozen_string_literal: true

require "spec_helper"

RSpec.describe RemoteDevelopment::Workspaces::Create::ToolsComponentInjector, feature_category: :remote_development do
  include_context 'with remote development shared fixtures'

  let(:agent) { create(:ee_cluster_agent, :with_remote_development_agent_config) }
  let(:other_registry_image_name) { 'other.registry.com/gitlab-org/gitlab-web-ide-vscode-fork/web-ide-injector' }
  let(:input_processed_devfile_name) { 'example.flattened-devfile.yaml' }
  let(:input_processed_devfile) { YAML.safe_load(read_devfile(input_processed_devfile_name)).to_h }
  let(:expected_processed_devfile_name) { 'example.tools-injected-devfile.yaml' }
  let(:expected_processed_devfile) { YAML.safe_load(read_devfile(expected_processed_devfile_name)).to_h }
  let(:value) do
    {
      params: {
        agent: agent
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

  it 'injects the tools injector component' do
    expect(returned_value[:processed_devfile]).to eq(expected_processed_devfile)
  end

  context "when allow_extensions_marketplace_in_workspace is disabled" do
    let(:expected_processed_devfile_name) { 'example.tools-injected-marketplace-disabled-devfile.yaml' }

    before do
      stub_feature_flags(allow_extensions_marketplace_in_workspace: false)
    end

    it 'injects the tools injector component' do
      expect(returned_value[:processed_devfile]).to eq(expected_processed_devfile)
    end
  end

  context 'when the project_editor_image setting is configured' do
    before do
      Settings.remote_development.project_editor_image = other_registry_image_name
    end

    it 'injects the specified image instead of the default' do
      components = returned_value.dig(:processed_devfile, "components")
      editor_injector_component = components.find { |component| component.fetch("name") == component_name }

      expect(editor_injector_component.dig('container', 'image')).to eq("#{other_registry_image_name}:2")
    end
  end
end
