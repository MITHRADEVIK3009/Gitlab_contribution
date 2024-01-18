# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class DropIndexProtectedEnvironmentsOnProjectId < Gitlab::Database::Migration[2.2]
  INDEX_NAME = 'index_protected_environments_on_project_id'

  disable_ddl_transaction!

  milestone '16.9'

  def up
    remove_concurrent_index_by_name :protected_environments, name: INDEX_NAME
  end

  def down
    add_concurrent_index :protected_environments, :project_id, name: INDEX_NAME
  end
end
