# frozen_string_literal: true

class AddNotesBulkOperationsUserIdFk < Gitlab::Database::Migration[2.2]
  milestone '17.11'
  disable_ddl_transaction!

  def up
    add_concurrent_foreign_key :notes_bulk_operations,
      :users,
      column: :user_id,
      on_delete: :nullify
  end

  def down
    with_lock_retries do
      remove_foreign_key_if_exists :notes_bulk_operations, column: :user_id,
        reverse_lock_order: true
    end
  end
end
