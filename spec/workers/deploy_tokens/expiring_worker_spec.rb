# frozen_string_literal: true

require 'spec_helper'

RSpec.describe DeployTokens::ExpiringWorker, feature_category: :continuous_delivery do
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

    context 'when feature flag is disabled' do
      let!(:expiring_token) do
        create(:deploy_token, :project_type, projects: [project], expires_at: 15.days.from_now.iso8601)
      end

      before do
        stub_feature_flags(deploy_token_expiring_notifications: false)
      end

      it 'does not send any notifications' do
        expect(NotificationService).not_to receive(:new)
        perform
      end

      it 'does not execute webhook' do
        expect(::Projects::TriggeredHooks).not_to receive(:execute)
        perform
      end
    end

    context 'when feature flag is enabled' do
      context 'when expiring deploy tokens have already been notified' do
        let_it_be(:already_notified_deploy_token_1) do
          create(
            :deploy_token,
            :project_type,
            projects: [project],
            expires_at: 5.days.from_now.iso8601,
            seven_days_notification_sent_at: 2.days.ago.iso8601
          )
        end

        let_it_be(:already_notified_deploy_token_2) do
          create(
            :deploy_token,
            :project_type,
            projects: [project],
            expires_at: 4.days.from_now.iso8601,
            seven_days_notification_sent_at: 3.days.ago.iso8601
          )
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

        it 'does not execute webhook' do
          expect(::Projects::TriggeredHooks).not_to receive(:execute)
          perform
        end
      end

      context 'when tokens expire within 30 days' do
        let!(:expiring_token) do
          create(:deploy_token, :project_type, projects: [project], expires_at: 15.days.from_now.iso8601)
        end

        let!(:expiring_token2) do
          create(:deploy_token, :project_type, projects: [project], expires_at: 20.days.from_now.iso8601)
        end

        let!(:notified_token) do
          create(:deploy_token, :project_type, projects: [project], expires_at: 25.days.from_now.iso8601,
            thirty_days_notification_sent_at: Time.current)
        end

        let!(:not_expiring_token) do
          create(:deploy_token, :project_type, projects: [project], expires_at: 6.months.from_now.iso8601)
        end

        let!(:revoked_token) do
          create(:deploy_token, :project_type, :revoked, projects: [project], expires_at: 28.days.from_now.iso8601)
        end

        it 'uses notification service to send emails to all users for each token' do
          expect_next_instance_of(NotificationService) do |notification_service|
            project.owners_and_maintainers.each do |user|
              expect(notification_service).to receive(:deploy_token_about_to_expire)
                .with(user, expiring_token.name, project, hash_including(days_to_expire: 30))
              expect(notification_service).to receive(:deploy_token_about_to_expire)
                .with(user, expiring_token2.name, project, hash_including(days_to_expire: 30))
              expect(notification_service).not_to receive(:deploy_token_about_to_expire)
                .with(user, not_expiring_token.name, project, hash_including(days_to_expire: 30))
              expect(notification_service).not_to receive(:deploy_token_about_to_expire)
                .with(user, notified_token.name, project, hash_including(days_to_expire: 30))
              expect(notification_service).not_to receive(:deploy_token_about_to_expire)
                .with(user, revoked_token.name, project, hash_including(days_to_expire: 30))
            end
          end

          perform
        end

        it 'marks the notification as delivered', :freeze_time do
          expect(expiring_token.thirty_days_notification_sent_at).to be_nil
          expect(expiring_token2.thirty_days_notification_sent_at).to be_nil
          expect(not_expiring_token.thirty_days_notification_sent_at).to be_nil
          expect(notified_token.thirty_days_notification_sent_at).to eq(Time.current)

          perform

          expect(expiring_token.reload.thirty_days_notification_sent_at).to eq(Time.current)
          expect(expiring_token2.reload.thirty_days_notification_sent_at).to eq(Time.current)
          expect(not_expiring_token.reload.thirty_days_notification_sent_at).to be_nil
          expect(notified_token.reload.thirty_days_notification_sent_at).to eq(Time.current)
        end
      end

      context 'when tokens expire within 60 days' do
        let!(:expiring_token) do
          create(:deploy_token, :project_type, projects: [project], expires_at: 36.days.from_now.iso8601)
        end

        let!(:expiring_token2) do
          create(:deploy_token, :project_type, projects: [project], expires_at: 47.days.from_now.iso8601)
        end

        let!(:notified_token) do
          create(:deploy_token, :project_type, projects: [project], expires_at: 55.days.from_now.iso8601,
            sixty_days_notification_sent_at: Time.current)
        end

        let!(:not_expiring_token) do
          create(:deploy_token, :project_type, projects: [project], expires_at: 6.months.from_now.iso8601)
        end

        let!(:revoked_token) do
          create(:deploy_token, :project_type, :revoked, projects: [project], expires_at: 58.days.from_now.iso8601)
        end

        it 'uses notification service to send emails to all users for each token' do
          expect_next_instance_of(NotificationService) do |notification_service|
            project.owners_and_maintainers.each do |user|
              expect(notification_service).to receive(:deploy_token_about_to_expire)
                .with(user, expiring_token.name, project, hash_including(days_to_expire: 60))
              expect(notification_service).to receive(:deploy_token_about_to_expire)
                .with(user, expiring_token2.name, project, hash_including(days_to_expire: 60))
              expect(notification_service).not_to receive(:deploy_token_about_to_expire)
                .with(user, not_expiring_token.name, project, hash_including(days_to_expire: 60))
              expect(notification_service).not_to receive(:deploy_token_about_to_expire)
                .with(user, notified_token.name, project, hash_including(days_to_expire: 60))
              expect(notification_service).not_to receive(:deploy_token_about_to_expire)
                .with(user, revoked_token.name, project, hash_including(days_to_expire: 60))
            end
          end

          perform
        end

        it 'marks the notification as delivered', :freeze_time do
          expect(expiring_token.sixty_days_notification_sent_at).to be_nil
          expect(expiring_token2.sixty_days_notification_sent_at).to be_nil
          expect(not_expiring_token.sixty_days_notification_sent_at).to be_nil
          expect(notified_token.sixty_days_notification_sent_at).to eq(Time.current)

          perform

          expect(expiring_token.reload.sixty_days_notification_sent_at).to eq(Time.current)
          expect(expiring_token2.reload.sixty_days_notification_sent_at).to eq(Time.current)
          expect(not_expiring_token.reload.sixty_days_notification_sent_at).to be_nil
          expect(notified_token.reload.sixty_days_notification_sent_at).to eq(Time.current)
        end
      end

      context 'when no deploy tokens are within notification window' do
        let_it_be(:deploy_token_1) { create(:deploy_token, :project_type, expires_at: 75.days.from_now.iso8601) }
        let_it_be(:deploy_token_2) { create(:deploy_token, :project_type, expires_at: 64.days.from_now.iso8601) }

        it 'does not send any notifications' do
          expect(NotificationService).not_to receive(:new)
          perform
        end

        it 'does not execute webhook' do
          expect(::Projects::TriggeredHooks).not_to receive(:execute)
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
        let_it_be(:expired_deploy_token_1) do
          create(:deploy_token, :project_type, projects: [project], expires_at: 5.days.ago.iso8601)
        end

        let_it_be(:expired_deploy_token_2) do
          create(:deploy_token, :project_type, projects: [project], expires_at: 10.days.ago.iso8601)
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
        let_it_be(:revoked_deploy_token_1) do
          create(
            :deploy_token,
            :project_type, :revoked,
            expires_at: 5.days.ago.iso8601,
            projects: [project]
          )
        end

        it 'does not send notifications for revoked tokens' do
          expect(NotificationService).not_to receive(:new)
          perform
        end

        it 'does not execute webhook' do
          expect(::Projects::TriggeredHooks).not_to receive(:execute)
          perform
        end
      end

      context 'when project has no owners or maintainers' do
        let_it_be(:project_without_members) { create(:project) }

        let_it_be(:token_without_members) do
          create(:deploy_token, :project_type, expires_at: 5.days.from_now.iso8601, projects: [project_without_members])
        end

        before do
          project_without_members.project_members.delete_all
        end

        it 'does not send notifications' do
          notification_service = instance_double(NotificationService)
          allow(NotificationService).to receive(:new).and_return(notification_service)

          expect(notification_service).not_to receive(:deploy_token_about_to_expire)

          perform
        end
      end

      context 'when there are expiring deploy tokens' do
        let!(:expiring_seven_day_token) do
          create(:deploy_token, :project_type, projects: [project], expires_at: 6.days.from_now.iso8601)
        end

        let!(:expiring_thirty_day_token) do
          create(:deploy_token, :project_type, projects: [project], expires_at: 15.days.from_now.iso8601)
        end

        let!(:expiring_sixty_day_token) do
          create(:deploy_token, :project_type, projects: [project], expires_at: 45.days.from_now.iso8601)
        end

        let!(:revoked_token) do
          create(:deploy_token, :revoked, :project_type, projects: [project], expires_at: 5.days.from_now.iso8601)
        end

        let!(:not_expiring_token) do
          create(:deploy_token, :project_type, projects: [project], expires_at: 6.months.from_now.iso8601)
        end

        let!(:notified_token) do
          create(
            :deploy_token,
            :project_type,
            projects: [project],
            expires_at: 4.days.from_now.iso8601,
            seven_days_notification_sent_at: 2.days.ago.iso8601
          )
        end

        it 'processes all notification intervals' do
          expect(worker).to receive(:process_deploy_tokens).with(:seven_days)
          expect(worker).to receive(:process_deploy_tokens).with(:thirty_days)
          expect(worker).to receive(:process_deploy_tokens).with(:sixty_days)

          perform
        end

        it 'uses notification service to send emails to all users for each token' do
          expect_next_instance_of(NotificationService) do |notification_service|
            project.owners_and_maintainers.each do |user|
              expect(notification_service).to receive(:deploy_token_about_to_expire)
                .with(user, expiring_seven_day_token.name, project, hash_including(days_to_expire: 7))
              expect(notification_service).to receive(:deploy_token_about_to_expire)
                .with(user, expiring_thirty_day_token.name, project, hash_including(days_to_expire: 30))
              expect(notification_service).to receive(:deploy_token_about_to_expire)
                .with(user, expiring_sixty_day_token.name, project, hash_including(days_to_expire: 60))
            end
          end

          perform
        end

        it 'updates notification sent timestamps', :freeze_time do
          expect { perform }.to change {
            [
              expiring_seven_day_token.reload.seven_days_notification_sent_at,
              expiring_thirty_day_token.reload.thirty_days_notification_sent_at,
              expiring_sixty_day_token.reload.sixty_days_notification_sent_at
            ]
          }.from([nil, nil, nil]).to([Time.current, Time.current, Time.current])
        end

        it 'does not send duplicate notifications' do
          perform

          notification_service = instance_double(NotificationService)
          allow(NotificationService).to receive(:new).and_return(notification_service)

          expect(notification_service).not_to receive(:deploy_token_about_to_expire)
          perform
        end

        it 'avoids N+1 queries', :use_sql_query_cache do
          project1 = create(:project)
          user1 = create(:user)
          project1.add_maintainer(user1)
          create(:deploy_token, :project_type, projects: [project1], expires_at: 5.days.from_now.iso8601)

          control = ActiveRecord::QueryRecorder.new(skip_cached: false) do
            worker.perform
          end

          project2 = create(:project)
          user2 = create(:user)
          project2.add_maintainer(user2)
          create(:deploy_token, :project_type, projects: [project2], expires_at: 5.days.from_now.iso8601)

          expect { worker.perform }.not_to exceed_all_query_limit(control).with_threshold(2)
        end
      end

      context 'when testing project webhook execution with deploy token' do
        let!(:project_expiring_token) do
          create(:deploy_token, :project_type, projects: [project], expires_at: 6.days.from_now.iso8601)
        end

        let(:mock_wh_service) { double }

        it 'executes project deploy token webhook' do
          hook_data = {
            object_kind: 'deploy_token',
            event_name: 'expiring_deploy_token',
            interval: 'seven_days'
          }

          project_hook = create(:project_hook, project: project, resource_deploy_token_events: true)

          expect(Gitlab::DataBuilder::ResourceDeployTokenPayload).to receive(:build).and_return(hook_data)
          expect(mock_wh_service).to receive(:async_execute).once

          expect(WebHookService)
            .to receive(:new)
            .with(
              project_hook,
              hook_data,
              'resource_deploy_token_hooks',
              idempotency_key: anything
            ) { mock_wh_service }

          perform
        end
      end

      context 'with multiple batches of tokens' do
        let_it_be(:expiring_deploy_tokens) do
          create_list(:deploy_token, 4, :project_type, expires_at: 6.days.from_now.iso8601, projects: [project])
        end

        before do
          allow(described_class).to receive(:batch_size).and_return(2)
          allow(worker).to receive(:notification_intervals).and_return([:seven_days])
        end

        it 'uses last token in batch as min_expiry_date' do
          allow(DeployToken).to receive(:scope_for_notification_interval).and_call_original

          expect(DeployToken).to receive(:scope_for_notification_interval)
            .with(:seven_days, min_expires_at: nil).at_least(:once).and_call_original

          expect(DeployToken).to receive(:scope_for_notification_interval)
            .with(:seven_days, min_expires_at: expiring_deploy_tokens[1].expires_at).at_least(:once).and_call_original

          perform
        end

        context 'when iteration runs over time limit' do
          before do
            allow(worker).to receive(:over_time?).and_return(false, false, true)
          end

          it 'updates all tokens in accessible batches and requeues the job' do
            expect(described_class).to receive(:perform_in).with(described_class::REQUEUE_DELAY)

            worker.perform

            expiring_deploy_tokens.first(2).each do |token|
              token.reload
              expect(token.seven_days_notification_sent_at).not_to be_nil
            end
          end
        end
      end
    end
  end
end
