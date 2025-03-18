# frozen_string_literal: true

module API
  module Entities
    class BulkOperation < Grape::Entity
      expose :uuid
      expose :operation_type
      expose :target_resource
      expose :status
      expose :created_at
      expose :updated_at

      expose :notes_count, if: ->(bulk_operation, _) { bulk_operation.target_resource == 'notes' } do |bulk_operation|
        bulk_operation.notes.count
      end
    end
  end
end
