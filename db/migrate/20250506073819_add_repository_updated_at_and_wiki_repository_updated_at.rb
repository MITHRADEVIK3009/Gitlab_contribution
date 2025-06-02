# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class AddRepositoryUpdatedAtAndWikiRepositoryUpdatedAt < Gitlab::Database::Migration[2.3]
  milestone '18.0'

  disable_ddl_transaction!

  # rubocop:disable Migration/PreventAddingColumns -- We need to add new columns to project to respond to the issue
  # rubocop:disable Migration/Datetime -- Need the same type as the last_repository_updated_at column

  def up
    with_lock_retries do
      add_column :projects, :repository_updated_at, :datetime
      add_column :projects, :wiki_repository_updated_at, :datetime
    end
  end

  def down
    with_lock_retries do
      remove_column :projects, :repository_updated_at, if_exists: true
      remove_column :projects, :wiki_repository_updated_at, if_exists: true
    end
  end

  # rubocop:enable Migration/Datetime
  # rubocop:enable Migration/PreventAddingColumns
end
