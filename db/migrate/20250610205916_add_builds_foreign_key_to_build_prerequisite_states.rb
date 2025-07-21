# frozen_string_literal: true

class AddBuildsForeignKeyToBuildPrerequisiteStates < Gitlab::Database::Migration[2.3]
  include Gitlab::Database::PartitioningMigrationHelpers

  milestone '18.2'
  disable_ddl_transaction!

  def up
    add_concurrent_partitioned_foreign_key(
      :p_ci_build_prerequisite_states, :p_ci_builds,
      column: [:partition_id, :build_id],
      target_column: [:partition_id, :id],
      on_update: :cascade,
      on_delete: :cascade,
      reverse_lock_order: true
    )
  end

  def down
    with_lock_retries do
      remove_foreign_key_if_exists(:p_ci_build_prerequisite_states, column: [:partition_id, :build_id],
        reverse_lock_order: true)
    end
  end
end
