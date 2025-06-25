# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class AddFileFinalPathToPackagesPackageFiles < Gitlab::Database::Migration[2.3]
  disable_ddl_transaction!
  milestone '18.1'

  def up
    with_lock_retries do
      add_column :packages_package_files, :file_final_path, :text, if_not_exists: true
    end
      add_text_limit :packages_package_files, :file_final_path, 1024
  end

  def down
    with_lock_retries do
      remove_column :packages_package_files, :file_final_path, if_exists: true
    end
  end
end
