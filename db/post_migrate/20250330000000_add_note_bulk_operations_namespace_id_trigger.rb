# frozen_string_literal: true

class AddNoteBulkOperationsNamespaceIdTrigger < Gitlab::Database::Migration[2.2]
  milestone '17.11'

  def up
    install_sharding_key_assignment_trigger(
      table: :note_bulk_operations,
      sharding_key: :namespace_id,
      parent_table: :notes_bulk_operations,
      parent_sharding_key: :namespace_id,
      foreign_key: :bulk_operation_uuid
    )
  end

  def down
    remove_sharding_key_assignment_trigger(
      table: :note_bulk_operations,
      sharding_key: :namespace_id,
      parent_table: :notes_bulk_operations,
      parent_sharding_key: :namespace_id,
      foreign_key: :bulk_operation_uuid
    )
  end
end
