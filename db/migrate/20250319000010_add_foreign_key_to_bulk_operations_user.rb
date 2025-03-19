# frozen_string_literal: true

class AddForeignKeyToBulkOperationsUser < Gitlab::Database::Migration[2.2]
  milestone '17.10'
  disable_ddl_transaction!

  def up
    add_concurrent_foreign_key :bulk_operations,
      :users,
      column: :user_id,
      on_delete: :nullify,
      validate: false
  end

  def down
    with_lock_retries do
      remove_foreign_key_if_exists :bulk_operations, column: :user_id
    end
  end
end
