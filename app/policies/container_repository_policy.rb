# frozen_string_literal: true

class ContainerRepositoryPolicy < BasePolicy
  delegate { @subject.project }

  condition(:push_protected_from_user) do
    current_user_project_authorization_access_level = @user.max_member_access_for_project(project.id)
    break true if current_user_project_authorization_access_level == Gitlab::Access::NO_ACCESS

    # TODO: Check for `package_registry_access_level`
    # TODO: Consider caching (later)
    # TODO: Get advice from GitLab team where the best situation for this test is.
    # TODO: Consider feature toggle
    project.container_repository_protection_rules
      .for_container_path(@subject.path)
      .push_protection_applicable_for_access_level(current_user_project_authorization_access_level)
      .exists?
  end

  rule { push_protected_from_user }.prevent :create_container_image
  rule { push_protected_from_user }.prevent :update_container_image

  def project
    @subject.project
  end
end
