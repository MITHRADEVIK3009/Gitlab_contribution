# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class AddCargoMaxFileSizeToPlanLimit < Gitlab::Database::Migration[2.3]
  milestone '18.1'
  disable_ddl_transaction!

  def up
    add_column :plan_limits, :cargo_max_file_size, :bigint, default: 5368709120, null: false
  end

  def down
    remove_column :plan_limits, :cargo_max_file_size, if_exists: true
  end
end
