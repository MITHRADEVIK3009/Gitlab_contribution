# frozen_string_literal: true

module Packages
  class PackageProtectionRulePushFinder
    def initialize(package, current_user)
      @current_user = current_user
      @package = package

      validate_params!
    end

    def execute
      current_user_project_authorization_access_level = current_user.max_member_access_for_project(project.id)

      if current_user_project_authorization_access_level == Gitlab::Access::NO_ACCESS
        return ::Packages::Protection::Rule.none.to_a
      end

      project
        .package_protection_rules
        .for_package_type(package.package_type)
        .push_protection_applicable_for_access_level(current_user_project_authorization_access_level)
        .then { |scope| ::Packages::Protection::Rule.matching_package_name(package.name, scope) }
    end

    private

    attr_reader :current_user, :package

    delegate :project, to: :package, private: true

    def validate_params!
      raise ArgumentError, 'package cannot be nil' unless package
      raise ArgumentError, 'current_user cannot be nil' unless current_user
    end
  end
end
