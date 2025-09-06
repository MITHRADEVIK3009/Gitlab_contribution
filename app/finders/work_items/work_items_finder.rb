# frozen_string_literal: true

# WorkItem model inherits from Issue model. It's planned to be its extension
# with widgets support. Because WorkItems are internally Issues, WorkItemsFinder
# can be almost identical to IssuesFinder, except it should return instances of
# WorkItems instead of Issues
# Arguments:
#   klass - actual WorkItems class
#   current_user - currently logged in user, if any
#   params:
#     work_item_parent_ids: integer[] (list of work item ids)
#
module WorkItems
  class WorkItemsFinder < IssuesFinder
    include Gitlab::Utils::StrongMemoize
    include TimeFrameFilter

    def klass
      WorkItem
    end

    def params_class
      ::IssuesFinder::Params
    end

    private

    # Override IssuesFinder confidentiality to avoid ORs that cause seq scans.
    # Keep semantics: allow all when user can see all confidential items; honor explicit flags.
    def by_confidential(items)
      # If the caller explicitly requests only non-confidential, keep it simple and sargable.
      return items.public_only if params[:confidential] == false

      # If user can see all confidential items, no special handling needed.
      if Ability.allowed?(current_user, :read_all_resources) ||
          Ability.allowed?(current_user, :read_confidential_issues, params.parent) ||
          assignee_filter.includes_user?(current_user)
        return params[:confidential] == true ? items.confidential_only : items
      end

      # If explicitly confidential: intersect with visibility for confidential items only.
      return confidential_visible(items) if params[:confidential] == true

      # Default: public OR visible-confidential expressed as UNION to keep each branch indexable.
      public_scope  = items.public_only
      private_scope = confidential_visible(items)

      klass.from_union([public_scope, private_scope])
    end

    def confidential_visible(items)
      return items.none unless current_user

      conf = items.confidential_only

      author_scope   = conf.authored(current_user)
      assignee_scope = conf.assigned_to(current_user)

      member_exists_scope = conf.where_exists(
        current_user.authorizations_for_projects(
          min_access_level: Issues::ConfidentialityFilter::CONFIDENTIAL_ACCESS_LEVEL,
          related_project_column: 'issues.project_id'
        )
      )

      klass.from_union([author_scope, assignee_scope, member_exists_scope])
    end

    def filter_items(items)
      items = super(items)

      items = by_widgets(items)
      items = by_timeframe(items, with_namespace_cte: with_namespace_cte)
      items = by_work_item_parent_ids(items)
      items = by_negated_work_item_parent_ids(items)

      by_parent_wildcard_id(items)
    end

    def by_widgets(items)
      WorkItems::WidgetDefinition.available_widgets.each do |widget_class|
        widget_filter = widget_filter_for(widget_class)

        next unless widget_filter

        items = widget_filter.filter(items, params)
      end

      items
    end

    def widget_filter_for(widget_class)
      "WorkItems::Widgets::Filters::#{widget_class.name.demodulize.camelize}".constantize
    rescue NameError
      nil
    end

    def by_work_item_parent_ids(items)
      work_item_parent_ids = params[:work_item_parent_ids]

      return items unless work_item_parent_ids.present?

      parent_ids = if params[:include_descendant_work_items]
                     ::Gitlab::WorkItems::WorkItemHierarchy.new(WorkItem.id_in(work_item_parent_ids))
                                                           .base_and_descendants
                                                           .select(:id)
                   else
                     work_item_parent_ids
                   end

      # When filtering by parent IDs, we need to ensure we can find children
      # in both projects and groups, even if no explicit group parameter was passed.
      # We expand the base scope to also include group-level work items that the user can
      # access within the relevant groups. After expanding, we re-apply confidentiality
      # filtering to the expanded scope to avoid leaking confidential rows via the
      # expansion step. Finally, we anchor the query by joining through parent links,
      # which maintains the index-friendly plan the tests assert on.
      if should_include_group_items_for_parent_filtering?
        items = expand_items_for_parent_filtering(items)
        items = by_confidential(items)
      end

      items.with_work_item_parent_ids(parent_ids)
    end

    def by_negated_work_item_parent_ids(items)
      not_work_item_parent_ids = not_params[:work_item_parent_ids]
      return items unless not_work_item_parent_ids.present?

      items.not_in_parent_ids(not_work_item_parent_ids)
    end

    def by_parent_wildcard_id(items)
      wildcard = params[:parent_wildcard_id]&.to_s&.downcase

      case wildcard
      when ::IssuableFinder::Params::FILTER_NONE
        items.no_parent
      when ::IssuableFinder::Params::FILTER_ANY
        items.any_parent
      else
        items
      end
    end

    def should_include_group_items_for_parent_filtering?
      return false unless params[:work_item_parent_ids].present?
      # When a group context is provided (resolver passes group_id), EE's
      # WorkItemsFinder handles group-level items and permissions. Avoid
      # running our expansion path in that case to preserve all filters
      # (state, label, etc.) applied earlier in the pipeline.
      return false if params.group

      # Check if any of the parent work items are group-level
      WorkItem.has_group_level_parents?(params[:work_item_parent_ids])
    end

    def expand_items_for_parent_filtering(items)
      # Get the groups that contain the parent work items
      group_ids = WorkItem.group_ids_for_parents(params[:work_item_parent_ids])

      return items if group_ids.empty?

      # Create a union that includes both the original items and group-level work items
      # that the user has access to in the relevant groups
      accessible_group_ids = accessible_groups_for_parent_filtering(group_ids)
      return items if accessible_group_ids.empty?

      group_items = klass.in_accessible_namespaces(accessible_group_ids)

      # Return union of project items and group items
      klass.from_union([items, group_items])
    end

    def accessible_groups_for_parent_filtering(group_ids)
      return [] unless current_user

      groups = Group.id_in(group_ids)

      # For simplicity, check if user has read access to each group
      # This could be optimized with a bulk permission check
      accessible_ids = []
      groups.find_each do |group|
        accessible_ids << group.id if Ability.allowed?(current_user, :read_work_item, group)
      end

      accessible_ids
    end

    def accessible_projects
      return if exclude_projects?
      return if params.group && !include_descendants? # group-level work items are not supported in CE

      # Optimization: when filtering by a specific project, avoid the
      # public_or_visible_to_user scope which can produce an OR condition
      # leading to sequential scans on projects. The feature availability
      # scope still enforces the required access semantics for issues/work items.
      if params[:project_id].present?
        # For a specific project_id, compute the authorized projects separately
        # and return a materialized list to force the finder to use IN filters
        # rather than joining projects in the issues query.
        authorized = Project
          .id_in(params[:project_id])
          .public_or_visible_to_user(
            current_user,
            ProjectFeature.required_minimum_access_level(klass.base_class)
          )
          .with_feature_available_for_user(klass.base_class, current_user)
          .to_a

        return if authorized.empty?

        projects = authorized
      else
        projects = Project
          .public_or_visible_to_user(current_user, ProjectFeature.required_minimum_access_level(klass.base_class))
          .with_feature_available_for_user(klass.base_class, current_user)
      end

      projects = projects.in_namespace(params.group.self_and_descendant_ids) if params.group && include_descendants?
      projects = projects.id_in(params[:projects]) if params[:projects]
      # When project_id was provided we already applied it above

      projects
    end
    strong_memoize_attr :accessible_projects

    def with_namespace_cte
      false
    end

    def include_descendants?
      params.fetch(:include_descendants, false)
    end
    strong_memoize_attr :include_descendants?

    def include_ancestors?
      params.fetch(:include_ancestors, false)
    end
    strong_memoize_attr :include_ancestors?

    def exclude_projects?
      params.fetch(:exclude_projects, false)
    end
    strong_memoize_attr :exclude_projects?
  end
end

WorkItems::WorkItemsFinder.prepend_mod
