# frozen_string_literal: true

class RemoveEpicMetricsTable < Gitlab::Database::Migration[2.2]
  milestone '17.0'

  disable_ddl_transaction!

  def up
    drop_table :epic_metrics, if_exists: true
  end

  def down
    return if table_exists?(:epic_metrics)

    create_table :epic_metrics, id: false do |t|
      t.integer :epic_id, null: false
      t.timestamps_without_timezone null: false
    end
  end
end
