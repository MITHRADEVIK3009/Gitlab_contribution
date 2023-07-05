# frozen_string_literal: true

class CreatePackagesPackageProtectionRules < Gitlab::Database::Migration[2.1]
  def change
    create_table :packages_package_protection_rules do |t|
      t.text :package_name_pattern, limit: 255
      t.integer :package_type, limit: 2
      t.integer :push_protected_up_to_access_level
      t.references :project,
        null: false,
        default: nil,
        foreign_key: { on_delete: :cascade }

      t.timestamps_with_timezone null: false
    end
  end
end
