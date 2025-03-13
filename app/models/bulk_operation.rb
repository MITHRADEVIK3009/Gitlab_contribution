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

  belongs_to :user

  has_many :notes_bulk_operations, class_name: 'Notes::NoteBulkOperation'
  has_many :notes, through: :notes_bulk_operations

  validates :uuid, presence: true, uniqueness: true
  validates :operation_type, presence: true, inclusion: { in: ALLOWED_OPERATION_TYPES }
  validates :target_resource, inclusion: { in: ALLOWED_TARGET_RESOURCES }, allow_nil: true

  scope :notes_operations, -> { where(target_resource: 'notes') }
end
