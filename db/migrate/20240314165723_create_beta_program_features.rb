# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class CreateBetaProgramFeatures < Gitlab::Database::Migration[2.2]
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
  milestone '16.10'

  # Add dependent 'batched_background_migrations.queued_migration_version' values.
  # DEPENDENT_BATCHED_BACKGROUND_MIGRATIONS = []

  def change
    create_table :beta_program_features do |t|
      t.string :feature_id, null: false
      t.belongs_to :user
      t.belongs_to :group
      t.belongs_to :project
      t.boolean :enabled, null: false
      t.timestamps null: false
    end

    add_index :beta_program_features, [:feature_id, :user_id], unique: true
    add_index :beta_program_features, [:feature_id, :group_id], unique: true
    add_index :beta_program_features, [:feature_id, :project_id], unique: true
  end
end
