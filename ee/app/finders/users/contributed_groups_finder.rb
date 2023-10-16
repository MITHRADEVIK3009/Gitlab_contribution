# frozen_string_literal: true

module Users
  class ContributedGroupsFinder
    def initialize(user)
      @user = user
    end

    # Finds the groups "@user" contributed to, limited to either public groups
    # or groups visible to the given user.
    #
    # current_user - When given the list of the groups is limited to those only
    #                visible by this user.
    #
    # ignore_visibility - When true the list of groups will include all contributed
    #                     groups, regardless of their visibility to the current_user
    #
    # Returns an ActiveRecord::Relation.
    def execute(current_user = nil, ignore_visibility: false)
      # Do not show contributed groups if the user profile is private.
      return Group.none unless can_read_profile?(current_user)

      all_groups(current_user, ignore_visibility).order_id_desc
    end

    private

    def can_read_profile?(current_user)
      Ability.allowed?(current_user, :read_user_profile, @user)
    end

    def all_groups(current_user, ignore_visibility)
      groups = @user.contributed_groups
      return groups if ignore_visibility

      current_user ? groups.public_or_visible_to_user(current_user) : groups.public_to_user(current_user)
    end
  end
end
