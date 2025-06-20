# frozen_string_literal: true

module Resolvers
  module WorkItems
    # rubocop:disable Graphql/ResolverType -- the type is inherited from the parent class
    class ChildrenResolver < HierarchyResolver
      include SearchArguments
      include ::WorkItems::SharedFilterArguments
      include TimeFrameArguments

      argument :sort, Types::WorkItems::SortEnum,
        required: false,
        description: 'Sort work item child items.',
        default_value: :relative_position_asc

      def ready?(**args)
        validate_timeframe_limit!(args[:timeframe]) if args[:timeframe]

        super
      end

      def resolve(**args)
        return WorkItem.none unless object.present?

        # Use batch loading for simple hierarchy queries without complex filters
        if simple_hierarchy_query?(args)
          bulk_load_children(args)
        elsif feature_enabled?
          resolve_with_finder(args)
        else
          resolve_legacy(args)
        end
      end

      private

      # rubocop:disable Metrics/AbcSize, Metrics/CyclomaticComplexity, Metrics/PerceivedComplexity -- Method checks many filter conditions for simple query detection
      def simple_hierarchy_query?(args)
        # Use batch loading for simple queries without complex filtering
        # Avoid batch loading for queries with search, timeframe, or other complex filters
        return false unless args.is_a?(Hash)

        args[:search].blank? &&
          args[:timeframe].blank? &&
          args[:parent_ids].blank? &&
          args[:iids].blank? &&
          args[:label_name].blank? &&
          args[:assignee_usernames].blank? &&
          args[:assignee_wildcard_id].blank? &&
          args[:author_username].blank? &&
          args[:confidential].nil? &&
          args[:sort] == :relative_position_asc &&
          args[:types].blank? &&
          args[:milestone_title].blank? &&
          args[:milestone_wildcard_id].blank? &&
          args[:my_reaction_emoji].blank? &&
          args[:created_before].blank? &&
          args[:created_after].blank? &&
          args[:updated_before].blank? &&
          args[:updated_after].blank? &&
          args[:due_before].blank? &&
          args[:due_after].blank? &&
          args[:closed_before].blank? &&
          args[:closed_after].blank? &&
          args[:subscribed].blank? &&
          args[:not].blank? &&
          args[:or].blank?
      end
      # rubocop:enable Metrics/AbcSize, Metrics/CyclomaticComplexity, Metrics/PerceivedComplexity

      def feature_enabled?
        Feature.enabled?(:work_item_children_filter_sort, work_item.resource_parent)
      end

      def work_item
        object.work_item
      end

      def resolve_with_finder(args)
        # Check if parent_ids was provided before prepare_finder_params transforms it
        parent_ids_provided = args[:parent_ids].present?

        finder_params = prepare_finder_params(args)

        # Only set internal parent if parent_ids wasn't provided via API
        finder_params[:work_item_parent_ids] = [work_item.id] unless parent_ids_provided

        finder_params[:resource_parent] = work_item.resource_parent

        items = ::WorkItems::WorkItemsFinder.new(
          current_user,
          finder_params.compact
        ).execute

        # Apply timeframe filtering directly if present, since the finder won't apply it
        # for non-namespace-level queries due to performance constraints
        items = apply_timeframe_filter(items, args[:timeframe]) if args[:timeframe]

        offset_pagination(items)
      end

      def resolve_legacy(args)
        state = args[:state]
        # The object here is the hierarchy widget, not the work item itself
        children = object.children(state: state)
        return WorkItem.none unless children.any?

        children = children.inc_relations_for_permission_check unless children.loaded?
        authorized_work_items(children)
      end

      # rubocop:disable CodeReuse/ActiveRecord -- Direct query needed for work item children timeframe filtering
      def apply_timeframe_filter(items, timeframe)
        return items unless timeframe

        timeframe_params = transform_timeframe_parameters({ timeframe: timeframe })
        return items unless timeframe_params[:start_date] && timeframe_params[:end_date]

        start_date = timeframe_params[:start_date].to_date
        end_date = timeframe_params[:end_date].to_date

        # Use a simpler timeframe filter for work item children
        # that doesn't require the namespace_ids CTE
        items
          .joins(:dates_source)
          .where('work_item_dates_sources.start_date IS NOT NULL OR work_item_dates_sources.due_date IS NOT NULL')
          .where('work_item_dates_sources.start_date IS NULL OR work_item_dates_sources.start_date <= ?', end_date)
          .where('work_item_dates_sources.due_date IS NULL OR work_item_dates_sources.due_date >= ?', start_date)
      rescue ArgumentError
        items
      end
      # rubocop:enable CodeReuse/ActiveRecord

      def bulk_load_children(args)
        # For now, return legacy behavior but with better error handling
        resolve_legacy(args)
      end
    end
    # rubocop:enable Graphql/ResolverType
  end
end
