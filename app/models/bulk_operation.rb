# frozen_string_literal: true

class BulkOperation < ApplicationRecord # rubocop:disable Gitlab/BoundedContexts, Gitlab/NamespacedClass -- General purpose class doesn't belong to any specific bounded context
  include Gitlab::Utils::StrongMemoize

  ALLOWED_OPERATION_TYPES = %w[create update delete].freeze
  ALLOWED_TARGET_RESOURCES = %w[notes].freeze

  enum :status, {
    pending: 0,
    running: 1,
    completed: 2,
    failed: 3
  }

  belongs_to :user, optional: true, inverse_of: :bulk_operations
  belongs_to :namespace, inverse_of: :bulk_operations

  has_many :note_bulk_operations, class_name: 'BulkOperations::NoteBulkOperation', inverse_of: :bulk_operation
  has_many :notes, through: :note_bulk_operations

  validates :namespace, presence: true
  validates :uuid, presence: true, uniqueness: true
  validates :operation_type, presence: true, inclusion: { in: ALLOWED_OPERATION_TYPES }
  validates :target_resource, inclusion: { in: ALLOWED_TARGET_RESOURCES }, allow_nil: true

  scope :notes_operations, -> { where(target_resource: 'notes') }
end
