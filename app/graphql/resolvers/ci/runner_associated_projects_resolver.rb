# frozen_string_literal: true

module Resolvers
  module Ci
    class RunnerAssociatedProjectsResolver < RunnerProjectsResolver
      type Types::ProjectType.connection_type, null: true

      def resolve_with_lookahead(**args)
        return unless runner.project_type?

        # rubocop:disable CodeReuse/ActiveRecord
        BatchLoader::GraphQL.for(runner.id).batch(key: :runner_associated_projects) do |runner_ids, loader|
          unique_project_ids = nil

          if runner_ids.length == 1
            plucked_runner_and_project_ids = ::Ci::RunnerProject
                                               .select(:runner_id, :project_id)
                                               .where(runner_id: runner_ids)
                                               .pluck(:runner_id, :project_id)

            unique_project_ids = plucked_runner_and_project_ids.collect do |_runner_id, project_id|
              project_id
            end.uniq
            # It's safe to use the variable `runner` ONLY IF there is exactly one runner in `runner_ids`
            unique_project_ids = unique_project_ids.without(runner.owner.id)
          else
            runner_and_projects_with_row_number =
              ::Ci::RunnerProject
                .where(runner_id: runner_ids)
                .select('id, runner_id, project_id, ROW_NUMBER() OVER (PARTITION BY runner_id ORDER BY id ASC)')
            runner_and_associated_projects =
              ::Ci::RunnerProject
                .select(:id, :runner_id, :project_id)
                .from("(#{runner_and_projects_with_row_number.to_sql}) temp WHERE row_number != 1")
            associated_project_ids_by_runner_id =
              runner_and_associated_projects
                  .group_by(&:runner_id)
                  .transform_values { |runner_projects| runner_projects.pluck(:id) }
            unique_project_ids = associated_project_ids_by_runner_id.values.uniq

            # runner_ids.each do |runner_id|
            #   owner_project_id = associated_project_ids_by_runner_id[runner_id]
            #   loader.call(runner_id, projects_by_id[owner_project_id])
            # end
          end

          projects = ProjectsFinder
                       .new(current_user: current_user,
                         params: project_finder_params(args),
                         project_ids_relation: unique_project_ids)
                       .execute
          projects = apply_lookahead(projects)
          Preloaders::ProjectPolicyPreloader.new(projects, current_user).execute
          sorted_project_ids = projects.map(&:id)
          projects_by_id = projects.index_by(&:id)

          # In plucked_runner_and_project_ids, first() represents the runner ID, and second() the project ID,
          # so let's group the project IDs by runner ID
          project_ids_by_runner_id =
            plucked_runner_and_project_ids
              .group_by(&:first)
              .transform_values { |runner_id_and_project_id| runner_id_and_project_id.map(&:second) }
          # Reorder the project IDs according to the order in sorted_project_ids
          sorted_project_ids_by_runner_id =
            project_ids_by_runner_id.transform_values do |project_ids|
              sorted_project_ids.intersection(project_ids)
            end

          runner_ids.each do |runner_id|
            runner_project_ids = sorted_project_ids_by_runner_id[runner_id] || []
            runner_projects = runner_project_ids.map { |id| projects_by_id[id] }

            loader.call(runner_id, runner_projects)
          end
        end
        # rubocop:enable CodeReuse/ActiveRecord
      end
    end
  end
end
