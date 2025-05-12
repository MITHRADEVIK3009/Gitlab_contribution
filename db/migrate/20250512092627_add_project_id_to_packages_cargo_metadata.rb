# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class AddProjectIdToPackagesCargoMetadata < Gitlab::Database::Migration[2.3]
  milestone '18.0'

  def up
    add_column :packages_cargo_metadata, :project_id, :bigint
  end

  def down
    remove_column :packages_cargo_metadata, :project_id
  end
end
