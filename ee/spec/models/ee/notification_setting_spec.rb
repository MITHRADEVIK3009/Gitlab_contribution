# frozen_string_literal: true

require 'spec_helper'

RSpec.describe NotificationSetting do
  describe '.email_events' do
    subject { described_class.email_events(target) }

    context 'group' do
      let(:target) { build_stubbed(:group) }

      it 'appends EE specific events' do
        expect(subject).to match_array(
          [
            :new_release,
            :new_note,
            :new_issue,
            :reopen_issue,
            :close_issue,
            :reassign_issue,
            :issue_due,
            :new_merge_request,
            :push_to_merge_request,
            :reopen_merge_request,
            :close_merge_request,
            :reassign_merge_request,
            :change_reviewer_merge_request,
            :merge_merge_request,
            :failed_pipeline,
            :fixed_pipeline,
            :success_pipeline,
            :moved_project,
            :merge_when_pipeline_succeeds,
            :new_epic,
            :failed_pipeline_for_service_account,
            :success_pipeline_for_service_account,
            :fixed_pipeline_for_service_account
          ]
        )
      end
    end

    context 'project' do
      let(:target) { build_stubbed(:project) }

      it 'returns CE list' do
        expect(subject).to match_array(
          [
            :new_release,
            :new_note,
            :new_issue,
            :reopen_issue,
            :close_issue,
            :reassign_issue,
            :issue_due,
            :new_merge_request,
            :push_to_merge_request,
            :reopen_merge_request,
            :close_merge_request,
            :reassign_merge_request,
            :change_reviewer_merge_request,
            :merge_merge_request,
            :failed_pipeline,
            :fixed_pipeline,
            :success_pipeline,
            :moved_project,
            :merge_when_pipeline_succeeds,
            :approver,
            :failed_pipeline_for_service_account,
            :success_pipeline_for_service_account,
            :fixed_pipeline_for_service_account
          ]
        )
      end
    end

    context 'global' do
      let(:target) { nil }

      it 'appends EE specific events' do
        expect(subject).to match_array(
          [
            :new_release,
            :new_note,
            :new_issue,
            :reopen_issue,
            :close_issue,
            :reassign_issue,
            :issue_due,
            :new_merge_request,
            :push_to_merge_request,
            :reopen_merge_request,
            :close_merge_request,
            :reassign_merge_request,
            :change_reviewer_merge_request,
            :merge_merge_request,
            :failed_pipeline,
            :fixed_pipeline,
            :success_pipeline,
            :moved_project,
            :merge_when_pipeline_succeeds,
            :new_epic,
            :approver,
            :failed_pipeline_for_service_account,
            :success_pipeline_for_service_account,
            :fixed_pipeline_for_service_account
          ]
        )
      end
    end
  end
end
