# frozen_string_literal: true

class AddForeignKeyToNoteBulkOperationsNote < Gitlab::Database::Migration[2.2]
  milestone '17.10'
  disable_ddl_transaction!

  INDEX_NAME = 'index_note_bulk_operations_on_note_id'

  def up
    add_concurrent_index :note_bulk_operations, :note_id, name: INDEX_NAME

    add_concurrent_foreign_key :note_bulk_operations,
      :notes,
      column: :note_id,
      on_delete: :cascade,
      reverse_lock_order: true,
      validate: false
  end

  def down
    with_lock_retries do
      remove_foreign_key_if_exists :note_bulk_operations, column: :note_id,
        reverse_lock_order: true
    end

    remove_concurrent_index_by_name :note_bulk_operations, INDEX_NAME
  end
end
