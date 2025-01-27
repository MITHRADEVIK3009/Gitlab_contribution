# frozen_string_literal: true

class CreateBadgePriorities < Gitlab::Database::Migration[2.2]
  milestone '17.10'

  def up
    create_table :badge_priorities do |t| # rubocop:disable Migration/EnsureFactoryForTable -- No factory needed
      t.bigint :namespace_id, null: false
      t.bigint :badge_id, null: false
      t.integer :priority, null: false

      t.index :namespace_id
      t.index :badge_id

      t.timestamps_with_timezone null: false
    end
  end

  def down
    drop_table :badge_priorities
  end
end
