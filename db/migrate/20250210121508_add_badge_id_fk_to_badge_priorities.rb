# frozen_string_literal: true

class AddBadgeIdFkToBadgePriorities < Gitlab::Database::Migration[2.2]
  milestone '17.10'

  disable_ddl_transaction!

  def up
    add_concurrent_foreign_key :badge_priorities, :badges, column: :badge_id, on_delete: :cascade
  end

  def down
    with_lock_retries do
      remove_foreign_key :badge_priorities, column: :badge_id
    end
  end
end
