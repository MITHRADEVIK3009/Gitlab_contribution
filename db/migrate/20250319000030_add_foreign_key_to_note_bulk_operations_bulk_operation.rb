# frozen_string_literal: true

class AddForeignKeyToNoteBulkOperationsBulkOperation < Gitlab::Database::Migration[2.2]
  milestone '17.10'
  disable_ddl_transaction!

  def up
    add_concurrent_foreign_key :note_bulk_operations,
      :bulk_operations,
      column: :bulk_operation_uuid,
      target_column: :uuid,
      on_delete: :cascade,
      reverse_lock_order: true,
      validate: false
  end

  def down
    with_lock_retries do
      remove_foreign_key_if_exists :note_bulk_operations, column: :bulk_operation_uuid,
        reverse_lock_order: true
    end
  end
end
