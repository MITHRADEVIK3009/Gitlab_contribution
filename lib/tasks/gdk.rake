# frozen_string_literal: true

namespace :gdk do
  migrations = %w[
    migrate:update_telemetry_settings
  ]

  desc 'Run migration related to GDK setup'
  task migrate: migrations

  namespace :migrate do
    desc 'Update telemetry settings by enabling for GitLab team members and anonymizing usernames for all users'
    task :update_telemetry_settings do
      telemetry_enabled = GDK.config.telemetry.enabled
      is_team_member = GDK::Telemetry.team_member?
      should_update = telemetry_enabled || is_team_member

      if should_update
        GDK::Output.info('Telemetry has been enabled for GitLab team members.') if !telemetry_enabled && is_team_member

        GDK::Telemetry.update_settings('y')
      end
    end
  end
end
