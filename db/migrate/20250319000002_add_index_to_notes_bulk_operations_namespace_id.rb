# frozen_string_literal: true

class AddIndexToNotesBulkOperationsNamespaceId < Gitlab::Database::Migration[2.2]
  milestone '17.11'
  disable_ddl_transaction!

  INDEX_NAME = 'index_notes_bulk_operations_on_namespace_id'

  def up
    add_concurrent_index :notes_bulk_operations, :namespace_id, name: INDEX_NAME
  end

  def down
    remove_concurrent_index_by_name :notes_bulk_operations, INDEX_NAME
  end
end
