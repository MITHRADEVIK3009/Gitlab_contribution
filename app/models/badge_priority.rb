# frozen_string_literal: true

class BadgePriority < ApplicationRecord # rubocop:disable Gitlab/BoundedContexts, Gitlab/NamespacedClass -- Not sure about the correct one
  belongs_to :namespace
  belongs_to :badge

  validates :namespace_id, presence: true
  validates :badge_id, presence: true
  validates :priority, numericality: { only_integer: true, greater_than_or_equal_to: 0 }

  def self.create_or_update_priority(namespace_id:, badge_id:, priority:)
    badge_priority = find_or_initialize_by(namespace_id: namespace_id, badge_id: badge_id)
    badge_priority.priority = priority
    badge_priority.save!
  end

  def self.create_with_next_priority!(namespace_id:, badge_id:)
    create!(
      namespace_id: namespace_id,
      badge_id: badge_id,
      priority: next_priority_for(namespace_id)
    )
  end

  def self.reorder_priorities(namespace_id:)
    where(namespace_id: namespace_id)
      .order(:priority)
      .each_with_index do |priority, index|
      priority.update!(priority: index)
    end
  end

  def self.next_priority_for(namespace_id)
    where(namespace_id: namespace_id).maximum(:priority).to_i + 1
  end
end
