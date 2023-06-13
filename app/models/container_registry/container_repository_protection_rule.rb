# frozen_string_literal: true

module ContainerRegistry
  class ContainerRepositoryProtectionRule < ApplicationRecord
    self.table_name = 'container_registry_container_repository_protection_rules'

    belongs_to :project
    belongs_to :namespace

    validates :container_path, presence: true
    validates :container_tag, uniqueness: { scope: [:project_id, :namespace_id] }, if: :container_path_changed?
    validates :push_protected_up_to_access_level,
      inclusion: { in: [Gitlab::Access::NO_ACCESS, *Gitlab::Access.all_values] }
    validates :push_protected_up_to_access_level, presence: true
    validates :delete_protected_up_to_access_level,
      inclusion: { in: [Gitlab::Access::NO_ACCESS, *Gitlab::Access.all_values] }
    validates :delete_protected_up_to_access_level, presence: true

    scope :for_container_path, ->(container_path) { where(container_path: container_path) }

    scope :push_protection_applicable_for_access_level, ->(user_access_level) {
      where(push_protected_up_to_access_level: [
        Gitlab::Access::NO_ACCESS,
        user_access_level..
      ])
    }
  end
end
