# frozen_string_literal: true

module Packages
  module Protection
    class Rule < ApplicationRecord
      enum package_type: Packages::Package.package_types.slice(:npm)

      belongs_to :project, inverse_of: :package_protection_rules

      validates :package_name_pattern, presence: true, uniqueness: { scope: [:project_id, :package_type] },
        length: { maximum: 255 }
      validates :package_type, presence: true
      validates :push_protected_up_to_access_level, presence: true,
        inclusion: { in: [
          Gitlab::Access::DEVELOPER,
          Gitlab::Access::MAINTAINER,
          Gitlab::Access::OWNER
        ] }

      scope :for_package_type, ->(package_type) { where(package_type: package_type) }

      scope :push_protection_applicable_for_access_level, ->(user_access_level) do
        where(push_protected_up_to_access_level: user_access_level..)
      end

      def self.matching_package_name(package_name, scope)
        scope.select do |package_protection_rule|
          RefMatcher.new(package_protection_rule.package_name_pattern).matches?(package_name)
        end
      end
    end
  end
end
