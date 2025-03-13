# frozen_string_literal: true

class AddForeignKeyToNotesBulkOperationsBulkOperation < Gitlab::Database::Migration[2.2]
  milestone '17.10'
  disable_ddl_transaction!

  def up
    add_concurrent_foreign_key :notes_bulk_operations,
      :bulk_operations,
      column: :bulk_operation_id,
      on_delete: :cascade,
      reverse_lock_order: true,
      validate: false
  end

  def down
    with_lock_retries do
      remove_foreign_key_if_exists :notes_bulk_operations, column: :bulk_operation_id,
        reverse_lock_order: true
    end
  end
end
