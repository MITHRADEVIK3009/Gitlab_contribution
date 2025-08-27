# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Llm::MergeRequests::SummarizeNewMergeRequestService, :saas, feature_category: :code_review_workflow do
  let_it_be(:user) { create(:user) }
  let_it_be(:user_2) { create(:user) }
  let_it_be_with_reload(:group) { create(:group_with_plan, :public, plan: :ultimate_plan) }
  let_it_be(:project) { create(:project, :public, group: group) }

  let(:options) { {} }

  describe "#perform" do
    before do
      stub_ee_application_setting(should_check_namespace_plan: true)
      allow(user).to receive(:allowed_to_use?).with(:summarize_new_merge_request).and_return(true)

      group.add_developer(user)

      group.namespace_settings.update!(experiment_features_enabled: true)

      # Multiple base permissions are checked before executing this service
      # so we stub all permission checks to return true to avoid having to stub each one individually
      allow(user).to receive(:can?).and_return(true)

      allow(user)
        .to receive(:can?)
        .with(:access_summarize_new_merge_request, project)
        .and_return(true)
    end

    subject { described_class.new(user, project, options) }

    context "when testing validity" do
      shared_examples "returns an error" do
        it { expect(subject.execute).to be_error.and have_attributes(message: eq(described_class::INVALID_MESSAGE)) }
      end

      context "when resource is not a project" do
        subject { described_class.new(user, create(:issue), options) }

        it_behaves_like "returns an error"
      end

      context "when user has no ability to access summarize_new_merge_request" do
        before do
          allow(user)
            .to receive(:can?)
            .with(:access_summarize_new_merge_request, project)
            .and_return(false)
        end

        it_behaves_like "returns an error"
      end
    end

    it_behaves_like 'schedules completion worker' do
      let(:resource) { project }
      let(:action_name) { :summarize_new_merge_request }
    end
  end
end
