# frozen_string_literal: true

class AddOrderToUserAchievements < Gitlab::Database::Migration[2.1]
  def change
    add_column :user_achievements, :order, :int, null: false, default: 0
  end
end
