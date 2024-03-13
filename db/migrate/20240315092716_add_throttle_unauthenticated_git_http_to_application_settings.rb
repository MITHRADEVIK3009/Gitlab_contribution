# frozen_string_literal: true

class AddThrottleUnauthenticatedGitHttpToApplicationSettings < Gitlab::Database::Migration[2.2]
  milestone '16.10'

  def change
    add_column :application_settings, :throttle_unauthenticated_git_http_enabled, :boolean, null: false,
      default: false, if_not_exists: true
    add_column :application_settings, :throttle_unauthenticated_git_http_requests_per_period, :integer, null: false,
      default: 3600, if_not_exists: true
    add_column :application_settings, :throttle_unauthenticated_git_http_period_in_seconds, :integer, null: false,
      default: 3600, if_not_exists: true
  end
end
