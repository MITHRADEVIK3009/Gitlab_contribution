# frozen_string_literal: true

module Resolvers
  module WorkItems
    # rubocop:disable Graphql/ResolverType -- the type is inherited from the parent class
    class ChildrenResolver < HierarchyResolver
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

      def resolve(state: nil, sort: :relative_position_asc)
        BatchLoader::GraphQL.for([object.work_item.id, state, sort]).batch(default_value: []) do |keys, loader|
          load_children_for_parents(keys, loader)
        end
      end

      private

      def load_children_for_parents(keys, loader)
        parent_ids = keys.map(&:first).uniq
        all_children = fetch_all_children(parent_ids)
        keys_by_state = keys.group_by { |k| k[1] }

        keys_by_state.each do |batch_state, batch_keys|
          children_for_state = filter_by_state(all_children, batch_state)
          process_sort_keys(children_for_state, batch_keys, loader)
        end
      end

      def fetch_all_children(parent_ids)
        # rubocop:disable CodeReuse/ActiveRecord -- legitimate use for batching
        WorkItem.joins(:parent_link)
          .where(work_item_parent_links: { work_item_parent_id: parent_ids })
          .inc_relations_for_permission_check
        # rubocop:enable CodeReuse/ActiveRecord
      end

      def filter_by_state(all_children, batch_state)
        if batch_state&.to_s.in?(%w[opened closed])
          # rubocop:disable GitlabSecurity/PublicSend -- safe with known state values
          all_children.public_send(batch_state)
          # rubocop:enable GitlabSecurity/PublicSend
        else
          all_children
        end
      end

      def process_sort_keys(children_for_state, batch_keys, loader)
        keys_by_sort = batch_keys.group_by { |k| k[2] }

        keys_by_sort.each do |batch_sort, sort_keys|
          children_for_sort = apply_batch_sorting(children_for_state, batch_sort)
          children_by_parent = children_for_sort.group_by { |child| child.parent_link.work_item_parent_id }

          sort_keys.each do |parent_id, req_state, req_sort|
            parent_children = children_by_parent[parent_id] || []
            authorized_children = authorize_children(parent_children)
            loader.call([parent_id, req_state, req_sort], authorized_children)
          end
        end
      end

      def apply_batch_sorting(children_for_state, batch_sort)
        if batch_sort.present? && batch_sort.to_s != 'relative_position_asc'
          children_for_state.sort_by_attribute(batch_sort)
        else
          apply_default_sorting(children_for_state)
        end
      end

      def apply_default_sorting(children_for_state)
        # rubocop:disable CodeReuse/ActiveRecord -- legitimate use for sorting
        children_for_state.joins(:parent_link)
          .reorder(WorkItem.work_item_children_keyset_order_config)
        # rubocop:enable CodeReuse/ActiveRecord
      end

      def authorize_children(parent_children)
        if parent_children.is_a?(Array)
          preload_resource_parents(parent_children) if current_user && parent_children.any?

          DeclarativePolicy.user_scope do
            parent_children.select { |work_item| Ability.allowed?(current_user, :read_work_item, work_item) }
          end
        else
          authorized_work_items(parent_children)
        end
      end

      def preload_resource_parents(work_items)
        return unless current_user

        projects = work_items.filter_map(&:project)
        ::Preloaders::UserMaxAccessLevelInProjectsPreloader.new(projects, current_user).execute if projects.any?

        namespaces = work_items.map(&:namespace)
        namespaces_from_projects = projects.map(&:namespace)
        group_namespaces = (namespaces + namespaces_from_projects).select { |n| n.type == ::Group.sti_name }

        ::Preloaders::GroupPolicyPreloader.new(group_namespaces, current_user).execute
      end
    end
    # rubocop:enable Graphql/ResolverType
  end
end
