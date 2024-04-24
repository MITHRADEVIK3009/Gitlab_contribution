# frozen_string_literal: true

class AddIndexConstraintToPipelineRefIid < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!
  milestone '17.0'
  INDEX_NAME = 'index_ci_pipelines_on_project_id_ref_ref_iid'

  def up
    add_concurrent_index :ci_pipelines, [:ci_ref_id, :ref_iid], unique: true, where: 'ref_iid IS NOT NULL',
      name: INDEX_NAME
  end

  def down
    remove_concurrent_index_by_name :ci_pipelines, INDEX_NAME
  end
end
