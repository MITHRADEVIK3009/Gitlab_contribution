# frozen_string_literal: true

class AddArchivedToNamespaces < Gitlab::Database::Migration[2.2]
  milestone '17.7'

  def change
    # rubocop:disable Migration/PreventAddingColumns -- archived will be queried everywhere we display groups - including for performance reasons
    add_column :namespaces, :archived, :boolean, default: false, null: false
    # rubocop:enable Migration/PreventAddingColumns
  end
end
