# frozen_string_literal: true

class AddUserFkToBounties < Gitlab::Database::Migration[2.2]
  milestone '17.2'

  disable_ddl_transaction!

  def up
    add_concurrent_foreign_key(
      :bounties,
      :users,
      column: :user_id,
      on_delete: :nullify
    )
  end

  def down
    with_lock_retries do
      remove_foreign_key_if_exists(
        :bounties,
        column: :user_id
      )
    end
  end
end
