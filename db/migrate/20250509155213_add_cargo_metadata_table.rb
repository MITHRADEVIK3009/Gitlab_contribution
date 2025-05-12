# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class AddCargoMetadataTable < Gitlab::Database::Migration[2.3]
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
  #
  # Configure the `gitlab_schema` to perform data manipulation (DML).
  # Visit: https://docs.gitlab.com/ee/development/database/migrations_for_multiple_databases.html
  # restrict_gitlab_migration gitlab_schema: :gitlab_main

  # Add dependent 'batched_background_migrations.queued_migration_version' values.
  # DEPENDENT_BATCHED_BACKGROUND_MIGRATIONS = []
  milestone '18.0'
  disable_ddl_transaction!

  def up
    create_table :packages_cargo_metadata, id: false do |t| # rubocop:disable Migration/EnsureFactoryForTable, Lint/RedundantCopDisableDirective -- False Positive
      t.references :package, primary_key: true, index: false, default: nil,
        foreign_key: { to_table: :packages_packages, on_delete: :cascade }, type: :bigint
      t.text :name
      t.jsonb :index_content

      t.timestamps_with_timezone null: false
    end

    add_text_limit :packages_cargo_metadata, :name, 64
  end

  def down
    drop_table :packages_cargo_metadata
  end
end
