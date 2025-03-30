# frozen_string_literal: true

class AddIndexToNoteBulkOperationsBulkOperationUuid < Gitlab::Database::Migration[2.2]
  milestone '17.11'
  disable_ddl_transaction!

  INDEX_NAME = 'index_note_bulk_operations_on_bulk_operation_uuid'

  def up
    add_concurrent_index :note_bulk_operations, :bulk_operation_uuid, name: INDEX_NAME
  end

  def down
    remove_concurrent_index_by_name :note_bulk_operations, INDEX_NAME
  end
end
