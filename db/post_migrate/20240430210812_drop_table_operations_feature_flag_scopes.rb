# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class DropTableOperationsFeatureFlagScopes < Gitlab::Database::Migration[2.2]
  milestone '17.0'

  def up
    drop_table :operations_feature_flag_scopes
  end

  def down
    create_table :operations_feature_flag_scopes do |t|
      t.boolean :active, null: false
      t.string :environment_scope, default: '*', null: false
      t.jsonb :strategies, default: '[{"name": "default", "parameters": {}}]', null: false
      t.datetime_with_timezone :created_at, null: false
      t.datetime_with_timezone :updated_at, null: false
    end
  end
end
