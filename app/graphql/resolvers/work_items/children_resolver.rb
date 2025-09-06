# frozen_string_literal: true

module Resolvers
  module WorkItems
    # rubocop:disable Graphql/ResolverType -- the type is inherited from the parent class
    class ChildrenResolver < HierarchyResolver
      prepend ::WorkItems::LookAheadPreloads

      argument :state, ::Types::WorkItemStateEnum,
        required: false,
        description: 'Current state of the child work items. Returns all states when omitted.'

      argument :sort, Types::WorkItems::SortEnum,
        required: false,
        description: 'Sort work item child items. Available only when the feature flag ' \
          '`work_item_children_filter_sort` is enabled.',
        default_value: :relative_position_asc,
        experiment: { milestone: '18.3' }

      def resolve_with_lookahead(state: nil, sort: :relative_position_asc)
        return WorkItem.none unless object.present?

        # Use WorkItemsFinder when feature flag is enabled (default), fallback to legacy for rollback safety
        if Feature.enabled?(:work_item_children_filter_sort, current_user)
          resolve_with_finder(state: state, sort: sort)
        else
          resolve_legacy(state: state)
        end
      end

      private

      def resolve_with_finder(state:, sort:)
        return WorkItem.none unless work_item&.id

        finder_params = {
          work_item_parent_ids: [work_item.id],
          sort: sort
        }

        # Provide resource parent context so EE finder can apply
        # group-aware permission checks and namespace expansion.
        resource_parent = work_item.resource_parent
        if resource_parent.is_a?(Project)
          finder_params[:project_id] = resource_parent.id
        elsif resource_parent.is_a?(Group)
          finder_params[:group_id] = resource_parent.id
          finder_params[:include_descendants] = true
        end

        # Add state filter if provided
        finder_params[:state] = state if state.present? && state.to_s.in?(%w[opened closed])

        items = ::WorkItems::WorkItemsFinder.new(current_user, finder_params).execute

        authorized_work_items(items)
      end

      def resolve_legacy(state:)
        children = object.children(state: state)
        return WorkItem.none unless children.any?

        children = apply_lookahead(children) unless children.loaded?
        authorized_work_items(children)
      end

      # Helper method to safely access the work item from the hierarchy widget object.
      # The resolver object is a WorkItems::Widgets::Hierarchy instance, and we need
      # the underlying work item for operations like accessing its ID and resource_parent.
      # The safe navigation (&.) handles cases where object might be nil during testing.
      def work_item
        object&.work_item
      end

      def use_finder_for_sorting?(sort)
        sort != :relative_position_asc && Feature.enabled?(:work_item_children_filter_sort, current_user)
      end

      def unconditional_includes
        [
          {
            project: { namespace: :route },
            namespace: { parent: :route }
          },
          *super
        ]
      end
    end
    # rubocop:enable Graphql/ResolverType
  end
end
