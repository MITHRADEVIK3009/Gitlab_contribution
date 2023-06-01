# frozen_string_literal: true

module Packages
  class PackageProtectionPolicy < ApplicationRecord
    belongs_to :project
    belongs_to :namespace

    validates :matching_package_name, presence: true
    validates :matching_package_name, uniqueness: { scope: [:project_id, :namespace_id] },
      if: :matching_package_name_changed?
    validates :publish_protected_up_to_access_level,
      inclusion: { in: [Gitlab::Access::NO_ACCESS, *Gitlab::Access.all_values] }
    validates :publish_protected_up_to_access_level, presence: true
    validates :unpublish_protected_up_to_access_level,
      inclusion: { in: [Gitlab::Access::NO_ACCESS, *Gitlab::Access.all_values] }
    validates :unpublish_protected_up_to_access_level, presence: true

    scope :for_package_name, ->(package_name) { where(matching_package_name: package_name) }
    scope :publish_protection_applicable_for_access_level, ->(user_access_level) {
                                                             where(publish_protected_up_to_access_level: [
                                                               Gitlab::Access::NO_ACCESS,
                                                               user_access_level..
                                                             ])
                                                           }
  end
end
