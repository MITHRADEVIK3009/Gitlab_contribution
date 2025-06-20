# frozen_string_literal: true

module Types
  module WorkItems
    module Widgets
      # Disabling widget level authorization as it might be too granular
      # and we already authorize the parent work item
      # rubocop:disable Graphql/AuthorizeTypes
      class HierarchyType < BaseObject
        graphql_name 'WorkItemWidgetHierarchy'
        description 'Represents a hierarchy widget'

        implements ::Types::WorkItems::WidgetInterface

        field :parent, ::Types::WorkItemType,
          null: true, complexity: 5,
          description: 'Parent work item.'

        field :children, ::Types::WorkItemType.connection_type,
          null: true, complexity: 5,
          description: 'Child work items.',
          resolver: Resolvers::WorkItems::ChildrenResolver,
          skip_type_authorization: [:read_work_item]

        field :ancestors, ::Types::WorkItemType.connection_type,
          null: true, complexity: 5,
          description: 'Ancestors (parents) of the work item.',
          extras: [:lookahead],
          resolver: Resolvers::WorkItems::AncestorsResolver,
          skip_type_authorization: [:read_work_item]

        field :has_children, GraphQL::Types::Boolean,
          null: false, description: 'Indicates if the work item has children.'

        field :has_parent, GraphQL::Types::Boolean,
          null: false, method: :has_parent?, description: 'Indicates if the work item has a parent.'

        field :rolled_up_counts_by_type, [::Types::WorkItems::WorkItemTypeCountsByStateType],
          null: false, description: 'Counts of descendant work items by work item type and state.',
          experiment: { milestone: '17.3' }

        field :depth_limit_reached_by_type, [::Types::WorkItems::WorkItemTypeDepthLimitReachedByType],
          null: false, description: 'Depth limit reached by allowed work item type.',
          experiment: { milestone: '17.4' }

        # rubocop: disable CodeReuse/ActiveRecord
        def has_children?
          BatchLoader::GraphQL.for(object.work_item.id).batch(default_value: false) do |ids, loader|
            links_for_parents = ::WorkItems::ParentLink.for_parents(ids)
                                           .select(:work_item_parent_id)
                                           .group(:work_item_parent_id)
                                           .reorder(nil)

            links_for_parents.each { |link| loader.call(link.work_item_parent_id, true) }
          end
        end
        # rubocop: enable CodeReuse/ActiveRecord

        alias_method :has_children, :has_children?

        # rubocop:disable GraphQL/ResolverMethodLength, CodeReuse/ActiveRecord
        def rolled_up_counts_by_type
          BatchLoader::GraphQL.for(object.work_item.id).batch(default_value: []) do |work_item_ids, loader|
            # Batch query to get all descendants and their ancestor relationships
            # This uses a recursive CTE to get all descendants efficiently
            sql = <<~SQL
              WITH RECURSIVE work_item_descendants(ancestor_id, descendant_id, depth) AS (
                SELECT work_item_parent_id as ancestor_id,#{' '}
                       work_item_id as descendant_id,#{' '}
                       1 as depth
                FROM work_item_parent_links#{' '}
                WHERE work_item_parent_id IN (#{work_item_ids.map { |id| ApplicationRecord.connection.quote(id) }.join(',')})
              #{'  '}
                UNION ALL
              #{'  '}
                SELECT wd.ancestor_id,#{' '}
                       wpl.work_item_id as descendant_id,#{' '}
                       wd.depth + 1
                FROM work_item_descendants wd
                JOIN work_item_parent_links wpl ON wpl.work_item_parent_id = wd.descendant_id
              )
              SELECT wd.ancestor_id,#{' '}
                     wi.work_item_type_id,#{' '}
                     wi.state_id,#{' '}
                     COUNT(*) as count
              FROM work_item_descendants wd
              JOIN issues wi ON wi.id = wd.descendant_id
              GROUP BY wd.ancestor_id, wi.work_item_type_id, wi.state_id
            SQL

            descendant_results = ApplicationRecord.connection.execute(sql)

            # Organize counts by ancestor_id
            descendant_counts = {}
            descendant_results.each do |row|
              ancestor_id = row['ancestor_id'].to_i
              type_id = row['work_item_type_id'].to_i
              state_id = row['state_id'].to_i
              count = row['count'].to_i

              descendant_counts[ancestor_id] ||= {}
              descendant_counts[ancestor_id][[type_id, state_id]] = count
            end

            # Get work item types for each parent work item
            work_item_types_by_parent = WorkItem.where(id: work_item_ids)
              .includes(work_item_type: { child_restrictions: :child_type })
              .index_by(&:id)

            work_item_ids.each do |work_item_id|
              parent_work_item = work_item_types_by_parent[work_item_id]
              next unless parent_work_item

              counts_by_type = parent_work_item.work_item_type.descendant_types.map do |descendant_type|
                open_count = descendant_counts.dig(work_item_id,
                  [descendant_type.id, WorkItem.available_states[:opened]]) || 0
                closed_count = descendant_counts.dig(work_item_id,
                  [descendant_type.id, WorkItem.available_states[:closed]]) || 0

                {
                  work_item_type: descendant_type,
                  counts_by_state: {
                    all: open_count + closed_count,
                    opened: open_count,
                    closed: closed_count
                  }
                }
              end

              loader.call(work_item_id, counts_by_type)
            end
          end
        end
        # rubocop:enable GraphQL/ResolverMethodLength, CodeReuse/ActiveRecord

        # rubocop:disable GraphQL/ResolverMethodLength, CodeReuse/ActiveRecord, Metrics/AbcSize, Metrics/CyclomaticComplexity, Metrics/PerceivedComplexity
        def depth_limit_reached_by_type
          BatchLoader::GraphQL.for(object.work_item.id).batch(default_value: []) do |work_item_ids, loader|
            # Get work items with their types and hierarchy restrictions
            work_items_with_types = WorkItem.where(id: work_item_ids)
              .includes(work_item_type: { child_restrictions: :child_type })
              .index_by(&:id)

            # Batch query to get ancestor chains for all work items
            # This gets the count of ancestors for each work item by type
            sql = <<~SQL
              WITH RECURSIVE work_item_ancestors(descendant_id, ancestor_id, ancestor_type_id, depth) AS (
                SELECT work_item_id as descendant_id,#{' '}
                       work_item_parent_id as ancestor_id,
                       parent_issues.work_item_type_id as ancestor_type_id,
                       1 as depth
                FROM work_item_parent_links wpl
                JOIN issues parent_issues ON parent_issues.id = wpl.work_item_parent_id
                WHERE work_item_id IN (#{work_item_ids.map { |id| ApplicationRecord.connection.quote(id) }.join(',')})
              #{'  '}
                UNION ALL
              #{'  '}
                SELECT wa.descendant_id,#{' '}
                       wpl.work_item_parent_id as ancestor_id,
                       parent_issues.work_item_type_id as ancestor_type_id,
                       wa.depth + 1
                FROM work_item_ancestors wa
                JOIN work_item_parent_links wpl ON wpl.work_item_id = wa.ancestor_id
                JOIN issues parent_issues ON parent_issues.id = wpl.work_item_parent_id
              )
              SELECT descendant_id,#{' '}
                     ancestor_type_id,#{' '}
                     COUNT(*) as ancestor_count
              FROM work_item_ancestors
              GROUP BY descendant_id, ancestor_type_id
            SQL

            ancestor_results = ApplicationRecord.connection.execute(sql)

            # Organize ancestor counts by work_item_id and type_id
            ancestor_counts = {}
            ancestor_results.each do |row|
              descendant_id = row['descendant_id'].to_i
              ancestor_type_id = row['ancestor_type_id'].to_i
              count = row['ancestor_count'].to_i

              ancestor_counts[descendant_id] ||= {}
              ancestor_counts[descendant_id][ancestor_type_id] = count
            end

            # Get hierarchy restrictions for all relevant type combinations
            all_restrictions = {}
            work_items_with_types.each_value do |work_item|
              work_item.work_item_type.descendant_types.each do |child_type|
                restriction = ::WorkItems::HierarchyRestriction.find_by_parent_type_id_and_child_type_id(
                  work_item.work_item_type_id,
                  child_type.id
                )
                all_restrictions[[work_item.work_item_type_id, child_type.id]] = restriction
              end
            end

            work_item_ids.each do |work_item_id|
              work_item = work_items_with_types[work_item_id]
              next unless work_item

              depth_limits = work_item.work_item_type.descendant_types.map do |child_type|
                restriction = all_restrictions[[work_item.work_item_type_id, child_type.id]]

                depth_limit_reached = if restriction&.maximum_depth
                                        if work_item.work_item_type_id == child_type.id
                                          # Same type hierarchy - count ancestors of same type + 1 (for current item)
                                          same_type_ancestor_count = ancestor_counts.dig(work_item_id,
                                            work_item.work_item_type_id) || 0
                                          (same_type_ancestor_count + 1) > restriction.maximum_depth
                                        else
                                          # Different type hierarchy - count all ancestors + 1 (for current item)
                                          total_ancestor_count = ancestor_counts[work_item_id]&.values&.sum || 0
                                          (total_ancestor_count + 1) > restriction.maximum_depth
                                        end
                                      else
                                        false
                                      end

                {
                  work_item_type: child_type,
                  depth_limit_reached: depth_limit_reached
                }
              end

              loader.call(work_item_id, depth_limits)
            end
          end
        end
        # rubocop:enable GraphQL/ResolverMethodLength, CodeReuse/ActiveRecord, Metrics/AbcSize, Metrics/CyclomaticComplexity, Metrics/PerceivedComplexity
      end
      # rubocop:enable Graphql/AuthorizeTypes
    end
  end
end
