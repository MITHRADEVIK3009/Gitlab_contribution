# frozen_string_literal: true

class AddComputeMinutesLimitToProjectCiCdSettings < Gitlab::Database::Migration[2.0]
  enable_lock_retries!

  def change
    add_column :project_ci_cd_settings, :compute_minutes_limit, :integer
  end
end
