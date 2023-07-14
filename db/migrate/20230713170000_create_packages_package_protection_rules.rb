# frozen_string_literal: true

class CreatePackagesPackageProtectionRules < Gitlab::Database::Migration[2.1]
  enable_lock_retries!

  def change
    create_table :packages_package_protection_rules do |t|
      t.references :project, null: false, default: nil, foreign_key: { on_delete: :cascade }
      t.timestamps_with_timezone null: false
      t.integer :push_protected_up_to_access_level
      t.integer :package_type, limit: 2
      t.text :package_name_pattern, limit: 255
    end
  end
end
