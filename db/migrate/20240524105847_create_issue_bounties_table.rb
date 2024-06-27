# frozen_string_literal: true

class CreateIssueBountiesTable < Gitlab::Database::Migration[2.2]
  enable_lock_retries!

  milestone '17.2'

  def change
    create_table :bounties do |t|
      t.bigint :issue_id, null: false
      t.bigint :user_id, null: false
      t.timestamps_with_timezone :created_at, null: false

      t.index :issue_id
      t.index :user_id
    end
  end
end
