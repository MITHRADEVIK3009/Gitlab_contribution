# frozen_string_literal: true

class RemoveProductAnalyticsEnabledColumn < Gitlab::Database::Migration[2.2]
  milestone '17.0'

  def up
    remove_column :namespace_settings, :product_analytics_enabled
  end

  def down
    add_column :namespace_settings, :product_analytics_enabled, :boolean, default: false
  end
end
