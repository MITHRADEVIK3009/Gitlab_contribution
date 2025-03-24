# frozen_string_literal: true

namespace :gdk do
  migrations = %w[
    migrate:anonymize_telemetry_username
  ]

  desc 'Run migration related to GDK setup'
  task migrate: migrations

  namespace :migrate do
    desc 'Replaces telemetry username with an anonymous ID'
    task :anonymize_telemetry_username do
      next unless GDK.config.telemetry.enabled?

      username = GDK.config.telemetry.username
      anonymized = /\A\h{32}\z/.match?(username)

      unless anonymized
        GDK::Telemetry.update_settings('')
        GDK::Output.info('Telemetry username has been anonymized.')
      end
    end
  end
end
