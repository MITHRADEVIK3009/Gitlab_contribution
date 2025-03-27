# frozen_string_literal: true

require "fast_spec_helper"

RSpec.describe RemoteDevelopment::AgentPrerequisitesOperations::Main, feature_category: :workspaces do
  let(:context_passed_along_steps) { {} }
  let(:rop_steps) do
    [
      [RemoteDevelopment::AgentPrerequisitesOperations::Fetcher, :map]
    ]
  end

  let(:expected_response) { { status: :success, payload: context[:response_payload] } }

  context 'when the agent context has an EMPTY shared_namespace string' do
    let(:context) { { agent: { workspace_namespace_mode: "", shared_namespace: "" } } }

    it 'returns a successful response with the expected payload' do
      expect(described_class.main(context)).to eq(expected_response)
    end
  end

  context 'when the agent context HAS a shared_namespace string' do
    let(:context) { { agent: { workspace_namespace_mode: "", shared_namespace: "something" } } }

    it 'returns a successful response with the expected payload' do
      expect(described_class.main(context)).to eq(expected_response)
    end
  end

  context 'when the agent context is invalid' do
    let(:context) { { response_payload: { invalid_key: 'value' } } }

    it 'raises UnmatchedResultError for unexpected results' do
      expect { described_class.main(context) }.to raise_error(Gitlab::Fp::UnmatchedResultError)
    end
  end
end
