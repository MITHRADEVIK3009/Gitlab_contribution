# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class CreateBuildPrerequisiteStates < Gitlab::Database::Migration[2.2]
  include Gitlab::Database::PartitioningMigrationHelpers

  # When using the methods "add_concurrent_index" or "remove_concurrent_index"
  # you must disable the use of transactions
  # as these methods can not run in an existing transaction.
  # When using "add_concurrent_index" or "remove_concurrent_index" methods make sure
  # that either of them is the _only_ method called in the migration,
  # any other changes should go in a separate migration.
  # This ensures that upon failure _only_ the index creation or removing fails
  # and can be retried or reverted easily.
  #

  disable_ddl_transaction!
  milestone '16.7'

  # Add dependent 'batched_background_migrations.queued_migration_version' values.
  # DEPENDENT_BATCHED_BACKGROUND_MIGRATIONS = []

  def up
    opts = {
      primary_key: [:build_id, :partition_id],
      options: 'PARTITION BY LIST (partition_id)',
      if_not_exists: true
    }
    with_lock_retries do
      create_table :p_ci_build_prerequisite_states, **opts do |t|
        t.bigint :project_id, null: false, unique: true
        t.bigint :partition_id, null: false
        t.bigint :build_id, null: false
        t.integer :state, null: true, limit: 2
        t.text :prereq, null: false, limit: 255
        t.text :message, null: true, limit: 255
        t.timestamps_with_timezone null: false
        t.index [:project_id, :build_id]
      end
    end
    add_concurrent_partitioned_foreign_key(
      :p_ci_build_prerequisite_states, :projects,
      column: [:project_id],
      target_column: [:id],
      on_update: :cascade,
      on_delete: :cascade,
      reverse_lock_order: true
    )
    add_concurrent_partitioned_foreign_key(
      :p_ci_build_prerequisite_states, :p_ci_builds,
      column: [:partition_id, :build_id],
      target_column: [:partition_id, :id],
      on_update: :cascade,
      on_delete: :cascade,
      reverse_lock_order: true
    )
    with_lock_retries do
      connection.execute(<<~SQL)
        LOCK TABLE p_ci_builds IN SHARE ROW EXCLUSIVE MODE;
        LOCK TABLE ONLY p_ci_build_prerequisite_states IN ACCESS EXCLUSIVE MODE;

        CREATE TABLE IF NOT EXISTS gitlab_partitions_dynamic.ci_build_prerequisite_states_100
          PARTITION OF p_ci_build_prerequisite_states
          FOR VALUES IN (100);

        CREATE TABLE IF NOT EXISTS gitlab_partitions_dynamic.ci_build_prerequisite_states_101
          PARTITION OF p_ci_build_prerequisite_states
          FOR VALUES IN (101);

        CREATE TABLE IF NOT EXISTS gitlab_partitions_dynamic.ci_build_prerequisite_states_102
          PARTITION OF p_ci_build_prerequisite_states
          FOR VALUES IN (102);
      SQL
    end
  end

  def down
    drop_table :p_ci_build_prerequisite_states
  end
end
