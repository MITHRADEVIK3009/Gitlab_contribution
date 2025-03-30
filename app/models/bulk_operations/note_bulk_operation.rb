# frozen_string_literal: true

# Join table for notes_bulk_operations and notes.
module BulkOperations # rubocop:disable Gitlab/BoundedContexts -- New bounded context suggestion
  class NoteBulkOperation < ApplicationRecord
    belongs_to :note, inverse_of: :note_bulk_operations
    belongs_to :bulk_operation,
      inverse_of: :note_bulk_operations,
      class_name: 'BulkOperations::NotesBulkOperation',
      foreign_key: :bulk_operation_uuid
  end
end
