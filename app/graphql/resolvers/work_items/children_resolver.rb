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
        experiment: { milestone: '18.2' }

      def ready?(**args)
        if args.key?(:sort) && args[:sort] != :relative_position_asc &&
            !Feature.enabled?(:work_item_children_filter_sort, current_user)
          return GraphQL::Execution::Skip
        end

        super
      end

      def resolve_with_lookahead(state: nil, sort: :relative_position_asc)
        return WorkItem.none unless object.present?

        # Use WorkItemsFinder for optimized queries when sorting is enabled
        if sort != :relative_position_asc && Feature.enabled?(:work_item_children_filter_sort, current_user)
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
          sort: sort,
          resource_parent: work_item.resource_parent
        }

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

      def work_item
        object&.work_item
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
