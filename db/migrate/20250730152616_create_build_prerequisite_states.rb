# frozen_string_literal: true

class CreateBuildPrerequisiteStates < Gitlab::Database::Migration[2.3]
  include Gitlab::Database::PartitioningMigrationHelpers

  milestone '18.4'

  def up
    opts = {
      primary_key: [:build_id, :partition_id],
      options: 'PARTITION BY LIST (partition_id)',
      if_not_exists: true
    }
    create_table :p_ci_build_prerequisite_states, **opts do |t|
      t.bigint :project_id, null: false
      t.bigint :partition_id, null: false
      t.bigint :build_id, null: false
      t.timestamps_with_timezone null: false
      t.integer :state, null: true, limit: 2
      t.integer :prereq_type, null: false, limit: 2
      t.text :message, null: true, limit: 255
      t.index :project_id
    end
  end

  def down
    drop_table :p_ci_build_prerequisite_states
  end
end
