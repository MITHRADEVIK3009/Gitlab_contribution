# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class CreatePackagesCargoMetadata < Gitlab::Database::Migration[2.3]
  disable_ddl_transaction!
  milestone '18.0'

  def change
    create_table :packages_cargo_metadata, id: false do |t| # rubocop:disable Migration/EnsureFactoryForTable, Lint/RedundantCopDisableDirective -- False Positive
      t.references :package, primary_key: true, index: false, default: nil,
        foreign_key: { to_table: :packages_packages, on_delete: :cascade }, type: :bigint
      t.text :name
      t.jsonb :index_content

      t.timestamps_with_timezone null: false
    end

    add_text_limit :packages_cargo_metadata, :name, 64
  end
end
