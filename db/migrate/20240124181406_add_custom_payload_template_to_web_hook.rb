# frozen_string_literal: true

class AddCustomPayloadTemplateToWebHook < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!
  milestone '16.9'

  def up
    add_column :web_hooks, :custom_payload_template, :text, null: true
    add_text_limit :web_hooks, :custom_payload_template, 4096
  end

  def down
    remove_column :web_hooks, :custom_payload_template
  end
end
