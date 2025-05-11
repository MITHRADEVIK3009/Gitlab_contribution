# frozen_string_literal: true

require 'spec_helper'

RSpec.describe DeployTokens::ExpiringWorker, type: :worker, feature_category: :system_access do
  subject(:worker) { described_class.new }

  let_it_be(:owner) { create(:user) }
  let_it_be(:maintainer) { create(:user) }
  let_it_be(:project) { create(:project) }

  before_all do
    project.add_owner(owner)
    project.add_maintainer(maintainer)
  end

  shared_examples 'sends notification about expiry of deploy tokens' do |interval, days_to_expire|
    context "for #{interval.to_s.humanize} notifications" do
      let(:expires_at) { days_to_expire.days.from_now.to_date.iso8601 }
      let!(:deploy_token) do
        create(:deploy_token, expires_at: expires_at, projects: [project], deploy_token_type: :project_type)
      end

      it 'uses notification service to send the email to owners and maintainers' do
        expect_next_instance_of(NotificationService) do |notification_service|
          project.owners_and_maintainers.each do |user|
            expect(notification_service).to receive(:deploy_token_about_to_expire).with(
              user, project, deploy_token.name, hash_including(days_to_expire: days_to_expire)
            )
          end
        end

        worker.perform
      end

      it "marks the #{interval} notification as delivered", :freeze_time do
        expect do
          worker.perform
        end.to change { deploy_token.reload.send(:"#{interval}_notification_sent_at") }.from(nil).to(Time.current)
      end
    end
  end

  include_examples 'sends notification about expiry of deploy tokens', :seven_days, 7
  include_examples 'sends notification about expiry of deploy tokens', :thirty_days, 30
  include_examples 'sends notification about expiry of deploy tokens', :sixty_days, 60

  describe '#perform' do
    context 'when a token needs to be notified' do
      let!(:expiring_token) do
        create(:deploy_token, expires_at: 5.days.from_now.to_date.iso8601, projects: [project],
          deploy_token_type: :project_type)
      end

      let!(:notified_token) do
        create(:deploy_token,
          expires_at: 5.days.from_now.to_date.iso8601,
          projects: [project],
          deploy_token_type: :project_type,
          seven_days_notification_sent_at: Time.current)
      end

      let!(:not_expiring_token) do
        create(:deploy_token, expires_at: 6.months.from_now.to_date.iso8601, projects: [project],
          deploy_token_type: :project_type)
      end

      it 'uses notification service to send the email' do
        expect_next_instance_of(NotificationService) do |notification_service|
          project.owners_and_maintainers.each do |user|
            expect(notification_service).to receive(:deploy_token_about_to_expire).with(
              user, project, expiring_token.name, hash_including(days_to_expire: 7)
            )
          end
        end

        worker.perform
      end

      it 'marks the notification as delivered', :freeze_time do
        expect do
          worker.perform
        end.to change { expiring_token.reload.seven_days_notification_sent_at }.from(nil).to(Time.current)
      end

      it 'avoids N+1 queries', :use_sql_query_cache do
        control = ActiveRecord::QueryRecorder.new(skip_cached: false) { worker.perform }

        project2 = create(:project)
        user2 = create(:user)
        project2.add_owner(user2)
        create(:deploy_token, expires_at: 5.days.from_now.to_date.iso8601, projects: [project2],
          deploy_token_type: :project_type)

        expect { worker.perform }.not_to exceed_all_query_limit(control).with_threshold(2)
      end
    end

    context 'when no tokens need to be notified' do
      let!(:pat) do
        create(:deploy_token,
          expires_at: 5.days.from_now.to_date.iso8601,
          projects: [project],
          deploy_token_type: :project_type,
          seven_days_notification_sent_at: Time.current)
      end

      it "doesn't call notification services" do
        expect(worker).not_to receive(:notification_service)
        worker.perform
      end

      it "doesn't change the notification delivered of the token" do
        expect { worker.perform }.not_to change { pat.reload.seven_days_notification_sent_at }
      end
    end

    context 'with multiple batches of tokens' do
      let!(:expiring_tokens) do
        create_list(:deploy_token, 4, expires_at: 6.days.from_now.to_date.iso8601, projects: [project],
          deploy_token_type: :project_type)
      end

      subject(:perform) { worker.perform }

      before do
        allow(described_class).to receive(:batch_size).and_return(2)
      end

      it 'uses last token in batch as min_expiry_date' do
        allow(DeployToken).to receive(:scope_for_notification_interval).and_call_original
        expect(DeployToken).to receive(:scope_for_notification_interval).with(:seven_days,
          min_expires_at: expiring_tokens.first.expires_at).and_call_original
        perform
      end
    end
  end
end
