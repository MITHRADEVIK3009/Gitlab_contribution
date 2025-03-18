# frozen_string_literal: true

class AddNotificationColsToDeployTokens < Gitlab::Database::Migration[2.2]
  milestone '17.10'

  def up
    add_column :deploy_tokens, :seven_days_notification_sent_at, :datetime_with_timezone
    add_column :deploy_tokens, :thirty_days_notification_sent_at, :datetime_with_timezone
    add_column :deploy_tokens, :sixty_days_notification_sent_at, :datetime_with_timezone
  end

  def down
    remove_column :deploy_tokens, :seven_days_notification_sent_at
    remove_column :deploy_tokens, :thirty_days_notification_sent_at
    remove_column :deploy_tokens, :sixty_days_notification_sent_at
  end
end
