# frozen_string_literal: true

module Notes
  class NoteBulkOperation < ApplicationRecord
    self.table_name = "notes_bulk_operations"

    belongs_to :bulk_operation
    belongs_to :note
  end
end
