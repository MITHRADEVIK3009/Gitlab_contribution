# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Resolvers::Ci::RunnerManagersResolver, feature_category: :fleet_visibility do
  include GraphqlHelpers

  describe '#resolve' do
    subject(:runner_managers) do
      sync(resolve(described_class, obj: runner, args: args, ctx: { current_user: current_user }))
    end

    let_it_be(:project) { create(:project) }
    let_it_be(:current_user) { create(:user) }

    let_it_be(:runner) { create(:ci_runner, :project, projects: [project]) }
    let_it_be(:runner_manager) { create(:ci_runner_machine, runner: runner) }

    let(:args) { {} }

    context 'when user can see runner' do
      before_all do
        project.add_developer(current_user)
      end

      it 'returns runner managers' do
        expect(Ci::RunnerManagersFinder).to receive(:new).with(
          runner: runner, params: an_instance_of(Hash)
        ).once.and_call_original

        expect(runner_managers).to contain_exactly(runner_manager)
      end
    end

    context 'when user cannot see runner' do
      it 'does not return any runner managers' do
        expect(Ci::RunnerManagersFinder).not_to receive(:new)

        expect(runner_managers).to be_nil
      end
    end
  end
end
