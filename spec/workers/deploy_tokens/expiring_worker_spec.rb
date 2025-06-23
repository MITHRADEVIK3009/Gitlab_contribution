# frozen_string_literal: true

require 'spec_helper'

RSpec.describe DeployTokens::ExpiringWorker, type: :worker, feature_category: :system_access do
  subject(:worker) { described_class.new }

  let_it_be(:project) { create(:project) }
  let_it_be(:user) { create(:user) }
  let_it_be(:maintainer_1) { create(:user) }
  let_it_be(:maintainer_2) { create(:user) }
  let_it_be(:owner_1) { create(:user) }
  let_it_be(:owner_2) { create(:user) }

  before_all do
    project.add_maintainer(maintainer_1)
    project.add_maintainer(maintainer_2)
    project.add_owner(owner_1)
    project.add_owner(owner_2)
  end

  describe '#perform' do
    subject(:perform) { worker.perform }

    context 'when expiring deploy tokens have already been notified' do
      let_it_be(:already_notified_deploy_token_1) do
        create(
          :deploy_token,
          :project_type,
          expires_at: 5.days.from_now.iso8601,
          seven_days_notification_sent_at: 2.days.ago.iso8601
        )
      end

      let_it_be(:already_notified_deploy_token_2) do
        create(
          :deploy_token,
          :project_type,
          expires_at: 4.days.from_now.iso8601,
          seven_days_notification_sent_at: 3.days.ago.iso8601
        )
      end

      before do
        create(:project_deploy_token, project: project, deploy_token: already_notified_deploy_token_1)
        create(:project_deploy_token, project: project, deploy_token: already_notified_deploy_token_2)
      end

      it 'does not send any notifications' do
        expect(NotificationService).not_to receive(:new)
        perform
      end

      it "doesn't update notification sent timestamps of deploy tokens" do
        perform
        expect(already_notified_deploy_token_1.reload.seven_days_notification_sent_at).not_to have_changed
        expect(already_notified_deploy_token_2.reload.seven_days_notification_sent_at).not_to have_changed
      end
    end

    context 'when no deploy tokens are within notification window' do
      let_it_be(:deploy_token_1) { create(:deploy_token, :project_type, expires_at: 75.days.from_now.iso8601) }
      let_it_be(:deploy_token_2) { create(:deploy_token, :project_type, expires_at: 64.days.from_now.iso8601) }

      it 'does not send any notifications' do
        expect(NotificationService).not_to receive(:new)
        perform
      end

      it "doesn't update notification sent timestamps of deploy tokens" do
        perform
        expect(already_notified_deploy_token_1.reload.seven_days_notification_sent_at).not_to have_changed
        expect(already_notified_deploy_token_2.reload.seven_days_notification_sent_at).not_to have_changed
      end
    end

    context 'when deploy tokens have already expired' do
      let_it_be(:expired_deploy_token_1) { create(:deploy_token, :project_type, expires_at: 5.days.ago.iso8601) }
      let_it_be(:expired_deploy_token_2) { create(:deploy_token, :project_type, expires_at: 10.days.ago.iso8601) }

      before do
        create(:project_deploy_token, project: project, deploy_token: expired_deploy_token_1)
        create(:project_deploy_token, project: project, deploy_token: expired_deploy_token_2)
      end

      it 'does not send any notifications' do
        expect(NotificationService).not_to receive(:new)
        perform
      end

      it "doesn't update notification sent timestamps of deploy tokens" do
        perform
        expect(already_notified_deploy_token_1.reload.seven_days_notification_sent_at).not_to have_changed
        expect(already_notified_deploy_token_2.reload.seven_days_notification_sent_at).not_to have_changed
      end
    end

    context 'when deploy tokens are revoked' do
      let_it_be(:revoked_deploy_token_1) do
        create(
          :deploy_token,
          :project_type, :revoked,
          expires_at: 5.days.ago.iso8601
        )
      end

      before do
        create(:project_deploy_token, project: project, deploy_token: revoked_deploy_token_1)
      end

      it 'does not send notifications for revoked tokens' do
        expect(NotificationService).not_to receive(:new)
        perform
      end
    end

    context 'when project has no owners or maintainers' do
      let(:project_without_members) { create(:project) }
      let!(:token_without_members) do
        create(:deploy_token, :project_type, expires_at: 5.days.from_now.iso8601)
      end

      before do
        project_without_members.project_members.delete_all
        create(:project_deploy_token, project: project_without_members, deploy_token: token_without_members)
      end

      it 'does not send notifications 1' do
        notification_service = instance_double(NotificationService)
        allow(NotificationService).to receive(:new).and_return(notification_service)

        expect(notification_service).not_to receive(:deploy_token_about_to_expire_email)

        perform
      end

      it 'does not send notifications 2' do
        puts "Users count: #{project_without_members.owners_and_maintainers.count}"
        expect(NotificationService).not_to receive(:new)
        perform
      end
    end
  end
end
