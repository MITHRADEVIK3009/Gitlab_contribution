# frozen_string_literal: true

module BulkOperations # rubocop:disable Gitlab/BoundedContexts -- New bounded context suggestion
  class NotesBulkOperation < ApplicationRecord
    include Gitlab::Utils::StrongMemoize

    enum :status, {
      pending: 0,
      running: 1,
      completed: 2,
      failed: 3
    }

    enum :operation_type, {
      create: 0,
      update: 1,
      delete: 2
    }, prefix: true

    belongs_to :user, optional: true, inverse_of: :notes_bulk_operations
    belongs_to :namespace, inverse_of: :notes_bulk_operations

    has_many :note_bulk_operations, class_name: 'BulkOperations::NoteBulkOperation', inverse_of: :bulk_operation
    has_many :notes, through: :note_bulk_operations

    validates :namespace, presence: true
    validates :status, presence: true
    validates :operation_type, presence: true
    validates :uuid, presence: true, uniqueness: true
  end
end
