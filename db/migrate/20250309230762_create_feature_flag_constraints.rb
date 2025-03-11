# frozen_string_literal: true

class CreateFeatureFlagConstraints < Gitlab::Database::Migration[2.2]
  milestone '17.10'

  def up
    create_table :operations_strategy_constraints do |t|
      t.text    :context_name, null: false, limit: 255
      t.text    :operator,     null: false, limit: 32
      t.jsonb   :value,        null: false, limit: 255
      t.references :operations_strategies, foreign_key: { on_delete: :cascade },
        index: { name: :index_operations_strategy_constraints_on_strategies_id }
    end
  end

  def down
    drop_table :operations_strategy_constraints
  end
end
