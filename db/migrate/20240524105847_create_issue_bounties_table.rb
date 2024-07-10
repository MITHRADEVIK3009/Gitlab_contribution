# frozen_string_literal: true

class CreateIssueBountiesTable < Gitlab::Database::Migration[2.2]
  milestone '17.2'

  def change
    create_table :bounties do |t|
      t.bigint :issue_id, null: false, index: true
      t.bigint :user_id, null: false, index: true
      t.bigint :namespace_id, null: false, index: true
      t.timestamps_with_timezone null: false
    end
  end
end
