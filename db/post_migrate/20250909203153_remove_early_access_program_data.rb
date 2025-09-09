# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class RemoveEarlyAccessProgramData < Gitlab::Database::Migration[2.3]
  milestone '18.4'

  disable_ddl_transaction!

  def up
    drop_table :early_access_program_tracking_events, if_exists: true

    remove_columns :user_preferences, :early_access_program_participant, :early_access_program_tracking
    remove_columns :namespace_settings, :early_access_program_participant, :early_access_program_joined_by_id
  end

  def down
    create_table :early_access_program_tracking_events do |t|
      t.belongs_to :user, null: false, foreign_key: { on_delete: :cascade }
      t.text :event_name, null: false, index: :hash, limit: 255
      t.text :event_label, index: :hash, limit: 255
      t.text :category, index: :hash, limit: 255
      t.timestamps_with_timezone null: false
    end

    change_table :user_preferences, bulk: true do |t|
      t.boolean :early_access_program_participant, default: false, null: false
      t.boolean :early_access_program_tracking, default: false, null: false
    end

    change_table :namespace_settings, bulk: true do |t|
      t.boolean :early_access_program_participant, default: false, null: false
      t.bigint :early_access_program_joined_by_id
    end
  end
end
