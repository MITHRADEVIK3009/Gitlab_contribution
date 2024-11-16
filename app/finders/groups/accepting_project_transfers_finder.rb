# frozen_string_literal: true

module Groups
  class AcceptingProjectTransfersFinder
    def initialize(current_user)
      @current_user = current_user
    end

    def execute
      groups_accepting_project_transfers =
        [
          current_user.manageable_groups,
          owner_groups_originating_from_group_shares,
          *maintainer_groups_originating_from_group_shares
        ]

      union_sql = ::Gitlab::SQL::Union.new(groups_accepting_project_transfers).to_sql
      return Group.none if union_sql == "NULL"

      Group.from("(#{union_sql}) #{::Group.table_name}") # rubocop: disable CodeReuse/ActiveRecord -- union use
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
  end
end
