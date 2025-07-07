# frozen_string_literal: true

module DeployTokens
  class ExpiringWorker
    include ApplicationWorker
    include Gitlab::Utils::StrongMemoize
    idempotent!

    data_consistency :sticky

    include CronjobQueue

    feature_category :continuous_delivery

    MAX_TOKENS = 100
    MAX_RUNTIME = 3.minutes
    REQUEUE_DELAY = 2.minutes

    BATCH_SIZE = 100

    def self.batch_size
      BATCH_SIZE
    end

    def perform(*args)
      return unless Feature.enabled?(:deploy_token_expiring_notifications, Feature.current_request)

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
                                  .with_project_owners_and_maintainers
                                  .order_expires_at_asc
                                  .limit(self.class.batch_size)
                                  .load

        break if project_deploy_tokens.empty?

        project_deploy_tokens.each do |deploy_token|
          notify_users_of_deploy_token(deploy_token, interval)
        end

        notification_updates = { "#{interval}_notification_sent_at" => Time.current }
        project_deploy_tokens.update_all(notification_updates)

        min_expires_at = project_deploy_tokens.last&.expires_at
        return if over_time?
      end
    end

    def notify_users_of_deploy_token(deploy_token, interval)
      deploy_token.projects.each do |project|
        next unless Feature.enabled?(:deploy_token_expiring_notifications, project)

        users = project.owners_and_maintainers
        next if users.empty?

        interval_days = DeployToken.notification_interval(interval)

        users.each do |user|
          with_context(user: user) do
            notification_service.deploy_token_about_to_expire(
              user,
              deploy_token.name,
              project,
              days_to_expire: interval_days
            )
          end
        end

        # Execute webhook
        execute_resource_deploy_token_web_hooks(deploy_token, interval, interval_days)
      end
    end

    def execute_resource_deploy_token_web_hooks(deploy_token, interval, days_to_expire)
      resources = deploy_token.project_type? ? deploy_token.projects : deploy_token.groups

      resources.each do |resource|
        next unless resource.has_active_hooks?(:resource_deploy_token_hooks)

        hook_data = Gitlab::DataBuilder::ResourceDeployTokenPayload.build(
          deploy_token,
          :expiring,
          resource,
          {
            days_to_expire: days_to_expire,
            interval: interval
          }
        )

        resource.execute_hooks(hook_data, :resource_deploy_token_hooks)
      end
    end

    def notification_service
      NotificationService.new
    end
    strong_memoize_attr :notification_service
  end
end
