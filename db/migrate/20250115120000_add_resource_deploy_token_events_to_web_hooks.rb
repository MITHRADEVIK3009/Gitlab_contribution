# frozen_string_literal: true

class AddResourceDeployTokenEventsToWebHooks < Gitlab::Database::Migration[2.2]
  milestone '17.8'

  def change
    add_column :web_hooks, :resource_deploy_token_events, :boolean, default: false, null: false
  end
end