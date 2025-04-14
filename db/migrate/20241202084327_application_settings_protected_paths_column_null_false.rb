# frozen_string_literal: true

class ApplicationSettingsProtectedPathsColumnNullFalse < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!
  milestone '17.11'

  def up
    change_column_null :application_settings, :protected_paths, false
  end

  def down
    change_column_null :application_settings, :protected_paths, true
  end
end
