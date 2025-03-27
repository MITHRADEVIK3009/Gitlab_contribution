# frozen_string_literal: true

require 'spec_helper'

RSpec.describe RemoteDevelopment::AgentPrerequisitesOperations::Fetcher, feature_category: :workspaces do
  let(:agent) { create(:cluster_agent) }

  let(:workspaces_agent_config) do
    create(:workspaces_agent_config, shared_namespace: shared_namespace, agent: agent)
  end

  let(:expected_response) do
    {
      workspace_namespace_mode: workspace_namespace_mode,
      shared_namespace: shared_namespace
    }
  end

  subject(:result) do
    described_class.fetch(agent: agent)
  end

  context "when shared_namespace is empty string" do
    let(:shared_namespace) { "" }
    let(:workspace_namespace_mode) { "unique" }

    it "the response payload has workspace_namespace_mode == unique" do
      expect(result).to eq(expected_response)
    end
  end

  context "when shared_namespace is NOT empty string" do
    let(:shared_namespace) { "something" }
    let(:workspace_namespace_mode) { "shared" }

    it "the response payload has workspace_namespace_mode == shared" do
      expect(result).to eq(expected_response)
    end
  end
end
