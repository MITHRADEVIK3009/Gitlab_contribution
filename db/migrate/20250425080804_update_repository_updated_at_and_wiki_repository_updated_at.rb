# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class UpdateRepositoryUpdatedAtAndWikiRepositoryUpdatedAt < Gitlab::Database::Migration[2.3]
  milestone '18.0'

  disable_ddl_transaction!
  restrict_gitlab_migration gitlab_schema: :gitlab_main

  def up
    old_values = Arel.sql("(projects.last_repository_updated_at)")

    update_column_in_batches(:projects, :repository_updated_at, old_values)
    update_column_in_batches(:projects, :wiki_repository_updated_at, old_values)
  end

  def down
    old_values = Arel.sql("(GREATEST(projects.repository_updated_at, projects.wiki_repository_updated_at))")

    update_column_in_batches(:projects, :last_repository_updated_at, old_values)
  end
end
