# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class AddRequireStepUpAuthenticationToNamespaces < Gitlab::Database::Migration[2.2]
  milestone '17.4'

  disable_ddl_transaction!

  def up
    add_column :namespaces, :require_step_up_authentication_through_omniauth_provider, :text, default: '', null: false # rubocop:disable Migration/AddColumnsToWideTables -- Disabling this cop as part of this POC
    add_text_limit :namespaces, :require_step_up_authentication_through_omniauth_provider, 255
  end

  def down
    remove_column :namespaces, :require_step_up_authentication_through_omniauth_provider
    remove_text_limit :namespaces, :require_step_up_authentication_through_omniauth_provider
  end
end
