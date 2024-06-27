# frozen_string_literal: true

class AddIssueFkToBounties < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!

  def change
    add_concurrent_foreign_key :bounties, :issue, column: :issue_id, on_delete: :cascade
  end
end
