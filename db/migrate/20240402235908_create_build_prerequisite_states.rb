# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class CreateBuildPrerequisiteStates < Gitlab::Database::Migration[2.2]
  # When using the methods "add_concurrent_index" or "remove_concurrent_index"
  # you must disable the use of transactions
  # as these methods can not run in an existing transaction.
  # When using "add_concurrent_index" or "remove_concurrent_index" methods make sure
  # that either of them is the _only_ method called in the migration,
  # any other changes should go in a separate migration.
  # This ensures that upon failure _only_ the index creation or removing fails
  # and can be retried or reverted easily.
  #
  # To disable transactions uncomment the following line and remove these
  # comments:
  # disable_ddl_transaction!
  milestone '16.7'

  # Add dependent 'batched_background_migrations.queued_migration_version' values.
  # DEPENDENT_BATCHED_BACKGROUND_MIGRATIONS = []

  def up
    opts = {
      primary_key: [:build_id, :partition_id],
      options: 'PARTITION BY LIST (partition_id)',
      if_not_exists: true
    }

    create_table :p_build_prerequisite_states, **opts do |t|
      t.bigint :project_id, null: false
      t.bigint :partition_id, null: false
      t.bigint :build_id, null: false
      t.integer :state, null: true
      t.text :prereq_id, null: false, limit: 255
      t.text :message, null: true, limit: 255
      t.timestamps_with_timezone null: false
      t.index [:project_id, :build_id]
    end

    add_concurrent_foreign_key(
      :p_ci_build_prerequisite_states, :p_ci_builds,
      column: [:partition_id, :build_id],
      target_column: [:partition_id, :id],
      on_update: :cascade,
      on_delete: :cascade,
      reverse_lock_order: true
    )
  end

  def down
    drop_table :p_ci_build_prerequisite_states
  end
end
