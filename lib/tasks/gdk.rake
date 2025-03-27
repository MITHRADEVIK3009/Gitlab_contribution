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

      GDK::Telemetry.update_settings('y')
    end
  end
end
