# frozen_string_literal: true
module Packages
  class PackagePolicy < BasePolicy
    delegate { @subject.project&.packages_policy_subject }

    condition(:is_protected) do
      break false if @user.is_a? DeployToken

      user_project_authorization_access_level = @user.max_member_access_for_project(@subject.project.id)
      @subject.project.package_protection_rules.for_push_exists?(access_level: user_project_authorization_access_level,
        package_name: @subject.name, package_type: @subject.package_type)
    end

    condition(:correct) do
      true
    end

    rule { correct }.policy do
      enable :write_package
    end

    rule { is_protected }.policy do
      prevent :write_package
    end
  end
end
