# frozen_string_literal: true
module Packages
  class PackagePolicy < BasePolicy
    delegate { subject.project&.packages_policy_subject }
    delegate { subject.project }

    condition(:push_protected_from_user) do
      next false if Feature.disabled?(:packages_protected_packages, project)

      # TODO: We will tackle this case as part of another issue
      # See link https://gitlab.com/gitlab-org/gitlab/-/issues/419537
      # For now, we just disregard deploy tokens and ensure the policy does not break
      # when a deploy token is passed / given.
      next false if user.is_a?(DeployToken)

      current_user_project_authorization_access_level =
        user.can_admin_all_resources? ? Gitlab::Access::ADMIN : user.max_member_access_for_project(project.id)
      next true if current_user_project_authorization_access_level == Gitlab::Access::NO_ACCESS

      project.package_protection_rules
             .for_package_type(subject.package_type)
             .push_protection_applicable_for_access_level(current_user_project_authorization_access_level)
             .matching_package_name(subject.name)
             .present?
    end

    rule { push_protected_from_user }.prevent :create_package

    private

    def project
      subject.project
    end
  end
end
