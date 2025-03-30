# frozen_string_literal: true

class AddNoteBulkOperationsBulkOperationUuidFk < Gitlab::Database::Migration[2.2]
  milestone '17.11'
  disable_ddl_transaction!

  def up
    add_concurrent_foreign_key :note_bulk_operations,
      :notes_bulk_operations,
      column: :bulk_operation_uuid,
      target_column: :uuid,
      on_delete: :cascade
  end

  def down
    with_lock_retries do
      remove_foreign_key_if_exists :note_bulk_operations, column: :bulk_operation_uuid,
        reverse_lock_order: true
    end
  end
end
