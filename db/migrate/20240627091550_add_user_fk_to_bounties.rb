# frozen_string_literal: true

class AddUserFkToBounties < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!

  milestone '17.2'

  def change
    add_concurrent_foreign_key :bounties, :users, column: :user_id, on_delete: :nullify
  end
end
