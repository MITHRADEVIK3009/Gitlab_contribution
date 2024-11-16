# frozen_string_literal: true

module Groups
  class AcceptingProjectCreationsFinder
    def initialize(current_user)
      @current_user = current_user
    end

    def execute
      groups_accepting_project_creations =
        [
          current_user
            .manageable_groups(include_groups_with_developer_maintainer_access: true),
          owner_groups_originating_from_group_shares,
          *maintainer_groups_originating_from_group_shares,
          *developer_groups_originating_from_group_shares
        ]

      union_sql = ::Gitlab::SQL::Union.new(groups_accepting_project_creations).to_sql
      return Group.none if union_sql == "NULL"

      # We move the UNION query into a materialized CTE to improve query performance during text search.
      union_query = ::Group.from("(#{union_sql}) #{::Group.table_name}") # rubocop: disable CodeReuse/ActiveRecord
      cte = Gitlab::SQL::CTE.new(:my_union_cte, union_query)

      Group.with(cte.to_arel).from(cte.alias_to(Group.arel_table)) # rubocop: disable CodeReuse/ActiveRecord
    end

    private

    attr_reader :current_user

    def owner_groups_originating_from_group_shares
      GroupGroupLink
        .with_owner_access
        .groups_accessible_via(
          groups_that_user_has_owner_access_via_direct_membership
          .select(:id)
        ).project_creation_allowed(current_user, ::Gitlab::Access::OWNER)
    end

    def groups_that_user_has_owner_access_via_direct_membership
      current_user.owned_groups
    end

    # This method has a same concept as developer_groups_originating_from_group_shares.
    # Refer to comments in developer_groups_originating_from_group_shares.
    def maintainer_groups_originating_from_group_shares
      [
        GroupGroupLink
          .with_maintainer_access
          .groups_accessible_via(
            groups_that_user_has_owner_or_maintainer_access_via_direct_membership
            .select(:id)
          ).project_creation_allowed(current_user, ::Gitlab::Access::MAINTAINER),
        GroupGroupLink
          .with_owner_or_maintainer_access
          .groups_accessible_via(
            groups_that_user_has_maintainer_access_via_direct_membership
            .select(:id)
          ).project_creation_allowed(current_user, ::Gitlab::Access::MAINTAINER)
      ]
    end

    def groups_that_user_has_owner_or_maintainer_access_via_direct_membership
      current_user.owned_or_maintainers_groups
    end

    def groups_that_user_has_maintainer_access_via_direct_membership
      current_user.maintainers_groups
    end

    def developer_groups_originating_from_group_shares
      # Example:
      #
      # Group A -----shared to---> Group B
      #

      # Now, there are 2 ways a user in Group A can get "Developer" access to Group B (and it's subgroups)
      [
        # 1. User has Developer or above access in Group A,
        # but the group_group_link has MAX access level set to Developer
        GroupGroupLink
          .with_developer_access
          .groups_accessible_via(
            groups_that_user_has_developer_access_and_above_via_direct_membership
            .select(:id)
          ).project_creation_allowed(current_user, ::Gitlab::Access::DEVELOPER),

        # 2. User has exactly Developer access in Group A,
        # but the group_group_link has MAX access level set to Developer or above.
        GroupGroupLink
          .with_developer_maintainer_owner_access
          .groups_accessible_via(
            groups_that_user_has_developer_access_via_direct_membership
            .select(:id)
          ).project_creation_allowed(current_user, ::Gitlab::Access::DEVELOPER)
      ]

      # Lastly, we should make sure that such groups indeed allow Developers to create projects in them,
      # based on the value of `groups.project_creation_level`,
      # which is why we use the scope .project_creation_allowed on each set.
    end

    def groups_that_user_has_developer_access_and_above_via_direct_membership
      current_user.developer_maintainer_owned_groups
    end

    def groups_that_user_has_developer_access_via_direct_membership
      current_user.developer_groups
    end
  end
end
