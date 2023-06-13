# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class CreateContainerRegistryContainerRepositoryProtectionRule < Gitlab::Database::Migration[2.1]
  # When using the methods "add_concurrent_index" or "remove_concurrent_index"
  # you must disable the use of transactions
  # as these methods can not run in an existing transaction.
  # When using "add_concurrent_index" or "remove_concurrent_index" methods make sure
  # that either of them is the _only_ method called in the migration,
  # any other changes should go in a separate migration.
  # This ensures that upon failure _only_ the index creation or removing fails
  # and can be retried or reverted easily.
  #
  # To disable transactions uncomment the following line and remove these
  # comments:
  # disable_ddl_transaction!

  def change
    create_table :container_registry_container_repository_protection_rules, if_not_exists: true do |t|
      t.text :container_path, limit: 255
      t.text :container_tag, limit: 255
      t.integer :push_protected_up_to_access_level
      t.integer :delete_protected_up_to_access_level
      t.references :project, null: false, index: { name: :i_container_repository_protection_rules_on_project_id }
      t.references :namespace, null: false, index: { name: :i_container_repository_protection_rules_on_namespace_id }

      t.timestamps_with_timezone null: false
    end
  end
end
