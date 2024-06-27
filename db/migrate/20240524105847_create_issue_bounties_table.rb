# frozen_string_literal: true

class CreateIssueBountiesTable < Gitlab::Database::Migration[2.2]
  enable_lock_retries!

  milestone '17.2'

  def change
    create_table :bounties do |t|
      t.references :issue, foreign_key: { on_delete: :nullify }
      t.references :user, foreign_key: { on_delete: :nullify }
      t.timestamps_with_timezone null: false
    end
  end
end
