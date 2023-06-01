# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class CreatePackagesPackageProtectionPolicies < Gitlab::Database::Migration[2.1]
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
    create_table :packages_package_protection_policies do |t|
      t.text :matching_package_name, limit: 255
      t.text :matching_package_type, limit: 255
      t.text :matching_package_version, limit: 255
      t.integer :publish_protected_up_to_access_level
      t.integer :unpublish_protected_up_to_access_level
      t.references :project, null: false
      t.references :namespace, null: false

      t.timestamps_with_timezone null: false
    end
  end
end
