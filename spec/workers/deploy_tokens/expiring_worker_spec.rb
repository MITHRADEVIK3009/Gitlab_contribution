# frozen_string_literal: true

require 'spec_helper'

RSpec.describe DeployTokens::ExpiringWorker, type: :worker, feature_category: :system_access do
  subject(:worker) { described_class.new }

  let_it_be(:project) { create(:project) }
  let_it_be(:user) { create(:user) }
  let_it_be(:maintainer) { create(:user) }
  let_it_be(:owner) { create(:user) }

  before_all do
    project.add_maintainer(maintainer)
    project.add_owner(owner)
  end

  describe '#perform' do
    subject(:perform) { worker.perform }

    context 'when expiring deploy tokens have already been notified' do
      let!(:already_notified_deploy_token_1) do
        create(
          :deploy_token,
          :project_type,
          expires_at: 5.days.from_now.iso8601,
          seven_days_notification_sent_at: 2.days.ago.iso8601
        )
      end

      let!(:already_notified_deploy_token_2) do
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
        expect { perform }.not_to change {
          [
            already_notified_deploy_token_1.reload.seven_days_notification_sent_at,
            already_notified_deploy_token_2.reload.seven_days_notification_sent_at
          ]
        }
      end
    end

    context 'when no deploy tokens are within notification window' do
      let!(:deploy_token_1) { create(:deploy_token, :project_type, expires_at: 75.days.from_now.iso8601) }
      let!(:deploy_token_2) { create(:deploy_token, :project_type, expires_at: 64.days.from_now.iso8601) }

      it 'does not send any notifications' do
        expect(NotificationService).not_to receive(:new)
        perform
      end

      it "doesn't update notification sent timestamps of deploy tokens" do
        expect { perform }.not_to change {
          [
            deploy_token_1.reload.seven_days_notification_sent_at,
            deploy_token_2.reload.seven_days_notification_sent_at
          ]
        }
      end
    end

    context 'when deploy tokens have already expired' do
      let!(:expired_deploy_token_1) { create(:deploy_token, :project_type, expires_at: 5.days.ago.iso8601) }
      let!(:expired_deploy_token_2) { create(:deploy_token, :project_type, expires_at: 10.days.ago.iso8601) }

      before do
        create(:project_deploy_token, project: project, deploy_token: expired_deploy_token_1)
        create(:project_deploy_token, project: project, deploy_token: expired_deploy_token_2)
      end

      it 'does not send any notifications' do
        expect(NotificationService).not_to receive(:new)
        perform
      end

      it "doesn't update notification sent timestamps of deploy tokens" do
        expect { perform }.not_to change {
          [
            expired_deploy_token_1.reload.seven_days_notification_sent_at,
            expired_deploy_token_2.reload.seven_days_notification_sent_at
          ]
        }
      end
    end

    context 'when deploy tokens are revoked' do
      let!(:revoked_deploy_token_1) do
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
      let!(:project_without_members) { create(:project) }
      let!(:token_without_members) do
        create(:deploy_token, :project_type, expires_at: 5.days.from_now.iso8601)
      end

      before do
        project_without_members.project_members.delete_all
        create(:project_deploy_token, project: project_without_members, deploy_token: token_without_members)
      end

      it 'does not send notifications' do
        notification_service = instance_double(NotificationService)
        allow(NotificationService).to receive(:new).and_return(notification_service)

        expect(notification_service).not_to receive(:deploy_token_about_to_expire_email)

        perform
      end
    end

    context 'when there are expiring deploy tokens' do
      let!(:expiring_seven_day_token) { create(:deploy_token, :project_type, expires_at: 6.days.from_now.iso8601) }
      let!(:expiring_thirty_day_token) { create(:deploy_token, :project_type, expires_at: 15.days.from_now.iso8601) }
      let!(:expiring_sixty_day_token) { create(:deploy_token, :project_type, expires_at: 45.days.from_now.iso8601) }
      let!(:revoked_token) { create(:deploy_token, :revoked, :project_type, expires_at: 5.days.from_now.iso8601) }
      let!(:not_expiring_token) { create(:deploy_token, :project_type, expires_at: 6.months.from_now.iso8601) }
      let!(:notified_token) do
        create(
          :deploy_token,
          :project_type,
          expires_at: 4.days.from_now.iso8601,
          seven_days_notification_sent_at: 2.days.ago.iso8601
        )
      end

      before do
        create(:project_deploy_token, project: project, deploy_token: expiring_seven_day_token)
        create(:project_deploy_token, project: project, deploy_token: expiring_thirty_day_token)
        create(:project_deploy_token, project: project, deploy_token: expiring_sixty_day_token)
        create(:project_deploy_token, project: project, deploy_token: revoked_token)
        create(:project_deploy_token, project: project, deploy_token: notified_token)
        create(:project_deploy_token, project: project, deploy_token: not_expiring_token)
      end

      it 'processes all notification intervals' do
        expect(worker).to receive(:process_deploy_tokens).with(:seven_days)
        expect(worker).to receive(:process_deploy_tokens).with(:thirty_days)
        expect(worker).to receive(:process_deploy_tokens).with(:sixty_days)

        perform
      end

      it 'sends notifications to project owners and maintainers using notification service' do
        notification_service = instance_double(NotificationService)
        allow(NotificationService).to receive(:new).and_return(notification_service)

        expect(notification_service).to receive(:deploy_token_about_to_expire_email)
          .with(maintainer, expiring_seven_day_token.name, project, a_hash_including(days_to_expire: 6))
        expect(notification_service).to receive(:deploy_token_about_to_expire_email)
          .with(maintainer, expiring_thirty_day_token.name, project, a_hash_including(days_to_expire: 15))
        expect(notification_service).to receive(:deploy_token_about_to_expire_email)
          .with(maintainer, expiring_sixty_day_token.name, project, a_hash_including(days_to_expire: 45))

        perform
      end

      it 'updates notification sent timestamps', :freeze_time do
        perform

        expect(expiring_seven_day_token.reload.seven_days_notification_sent_at).to eq(Time.current)
        expect(expiring_thirty_day_token.reload.thirty_days_notification_sent_at).to eq(Time.current)
        expect(expiring_sixty_day_token.reload.sixty_days_notification_sent_at).to eq(Time.current)
      end

      it 'does not send duplicate notifications' do
        perform

        notification_service = instance_double(NotificationService)
        allow(NotificationService).to receive(:new).and_return(notification_service)

        expect(notification_service).not_to receive(:deploy_token_about_to_expire_email)
        perform
      end
    end
  end
end
