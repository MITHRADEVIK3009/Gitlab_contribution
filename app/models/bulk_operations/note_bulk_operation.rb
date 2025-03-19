# frozen_string_literal: true

module BulkOperations # rubocop:disable Gitlab/BoundedContexts -- New bounded context suggestion
  class NoteBulkOperation < ApplicationRecord
    belongs_to :bulk_operation, inverse_of: :note_bulk_operations, foreign_key: :bulk_operation_uuid
    belongs_to :note, inverse_of: :note_bulk_operations

    before_save :ensure_namespace_id

    private

    def ensure_namespace_id
      self.namespace_id ||= bulk_operation.namespace_id
    end
  end
end
