# frozen_string_literal: true

module DeployTokens
  class ExpiringWorker
    include ApplicationWorker
    include CronjobQueue
    include Gitlab::Utils::StrongMemoize

    idempotent!
    data_consistency :sticky
    feature_category :system_access

    MAX_RUNTIME = 3.minutes
    REQUEUE_DELAY = 2.minutes
    BATCH_SIZE = 100

    def self.batch_size
      BATCH_SIZE
    end

    def perform(*args)
      @runtime_limiter = Gitlab::Metrics::RuntimeLimiter.new(MAX_RUNTIME)

      notification_intervals.each do |interval|
        process_deploy_tokens(interval)
        break if over_time?
      end

      self.class.perform_in(REQUEUE_DELAY, *args) if over_time?
    end

    private

    attr_reader :runtime_limiter

    delegate :over_time?, to: :runtime_limiter

    def notification_intervals
      DeployToken::NOTIFICATION_INTERVALS.keys
    end

    def process_deploy_tokens(interval = :seven_days)
      min_expires_at = nil

      loop do
        project_deploy_tokens = DeployToken
                           .scope_for_notification_interval(interval, min_expires_at: min_expires_at)
                           .project_token
                           .active
                           .with_owners_and_maintainers
                           .order_expires_at_asc
                           .limit(self.class.batch_size)
                           .load

        break if project_deploy_tokens.empty?

        project_deploy_tokens.each do |deploy_token|
          process_project_deploy_token(deploy_token, interval)
        end

        notification_updates = { "#{interval}_notification_sent_at" => Time.current }
        project_deploy_tokens.update_all(notification_updates)

        # Manually adjust query interval in case indexes don't update between loops
        min_expires_at = project_deploy_tokens.last&.expires_at
        return if over_time?
      end
    end

    def process_project_deploy_token(deploy_token, interval)
      deploy_token.projects.each do |project|
        next if project.nil?

        users = project.owners_and_maintainers

        interval_days = DeployToken.notification_interval(interval)

        users.each do |user|
          with_context(user: user) do
            notification_service.deploy_token_about_to_expire(
              user,
              project,
              deploy_token.name,
              days_to_expire: interval_days
            )
          end
        end
      end
    end

    def notification_service
      NotificationService.new
    end
    strong_memoize_attr :notification_service
  end
end
