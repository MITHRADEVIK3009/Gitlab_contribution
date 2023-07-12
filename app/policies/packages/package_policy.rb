# frozen_string_literal: true
module Packages
  class PackagePolicy < BasePolicy
    delegate { @subject.project&.packages_policy_subject }
    delegate { @subject.project }

    condition(:push_protected_from_user) do
      next false if Feature.disabled?(:packages_protected_packages)

      current_user_project_authorization_access_level = @user.max_member_access_for_project(project.id)
      next true if current_user_project_authorization_access_level == Gitlab::Access::NO_ACCESS

      # TODO: Add support for `package_version` (later)
      # TODO: Consider caching
      # TODO: Get advice from GitLab team where the best situation for this test is.
      project.package_protection_rules
             .for_package_type(@subject.package_type)
             .push_protection_applicable_for_access_level(current_user_project_authorization_access_level)
             .matching_package_name(@subject.name)
             .present?
    end

    rule { push_protected_from_user }.prevent :create_package

    def project
      @subject.project
    end
  end
end
