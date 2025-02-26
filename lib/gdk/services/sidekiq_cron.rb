# frozen_string_literal: true

module GDK
  module Services
    # A second sidekiq Service to enable cron polling with COVERBAND_ENABLED=false
    class SidekiqCron < Base
      def name
        'sidekiq-cron'
      end

      def command
        %(support/exec-cd gitlab bin/sidekiq-cluster cronjob --timeout #{config.gitlab.rails_background_jobs.timeout})
      end

      def enabled?
        config.gitlab.sidekiq_cron.enabled?
      end

      def env
        {
          COVERBAND_ENABLED: false,
          GITLAB_CRON_JOBS_POLL_INTERVAL: 1,
          SIDEKIQ_WORKERS: 1
        }
      end
    end
  end
end
