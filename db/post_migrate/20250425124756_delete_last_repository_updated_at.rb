# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class DeleteLastRepositoryUpdatedAt < Gitlab::Database::Migration[2.2]
  milestone '18.0'

  disable_ddl_transaction!

  # rubocop:disable Migration/Datetime -- Original last_repository_updated_at had datetime.

  def up
    with_lock_retries do
      remove_column :projects, :last_repository_updated_at
    end
  end

  def down
    with_lock_retries do
      add_column :projects, :last_repository_updated_at, :datetime, if_not_exists: true
    end
  end

  # rubocop:enable Migration/Datetime
end
