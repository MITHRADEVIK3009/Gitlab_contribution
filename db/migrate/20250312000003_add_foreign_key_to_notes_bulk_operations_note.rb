# frozen_string_literal: true

class AddForeignKeyToNotesBulkOperationsNote < Gitlab::Database::Migration[2.2]
  milestone '17.10'
  disable_ddl_transaction!

  def up
    add_concurrent_foreign_key :notes_bulk_operations,
      :notes,
      column: :note_id,
      on_delete: :cascade,
      reverse_lock_order: true,
      validate: false
  end

  def down
    with_lock_retries do
      remove_foreign_key_if_exists :notes_bulk_operations, column: :note_id,
        reverse_lock_order: true
    end
  end
end
