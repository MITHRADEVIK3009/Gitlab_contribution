# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html

class PrepareSemverIndexCiRunnerMachines < Gitlab::Database::Migration[2.1]
  INDEX_NAME = 'index_ci_machines_version'

  def up
    prepare_async_index :ci_runner_machines, :version, name: INDEX_NAME
  end

  def down
    unprepare_async_index :ci_runner_machines, :version, name: INDEX_NAME
  end
end
