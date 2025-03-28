# frozen_string_literal: true

namespace :gdk do
  migrations = %w[
    migrate:update_telemetry_settings
  ]

  desc 'Run migration related to GDK setup'
  task migrate: migrations

  namespace :migrate do
    desc 'Update settings to turn on telemetry for GitLab team members (determined by @gitlab.com email in git config) and anonymize usernames for all users'
    task :update_telemetry_settings do
      telemetry_enabled = GDK.config.telemetry.enabled
      is_team_member = GDK::Telemetry.team_member?
      should_update = telemetry_enabled || is_team_member

      if should_update
        GDK::Output.info('Telemetry has been automatically enabled for you as a GitLab team member.') if !telemetry_enabled && is_team_member

        GDK::Telemetry.update_settings('y')
      end
    end
  end
end
