# frozen_string_literal: true

class AddPipelineRefIid < Gitlab::Database::Migration[2.2]
  milestone '17.0'

  def up
    add_column :ci_pipelines, :ref_iid, :integer
    add_column :internal_ids, :ci_ref_id, :bigint
  end

  def down
    remove_column :ci_pipelines, :ref_iid, :integer
    remove_column :internal_ids, :ci_ref_id, :bigint
  end
end
