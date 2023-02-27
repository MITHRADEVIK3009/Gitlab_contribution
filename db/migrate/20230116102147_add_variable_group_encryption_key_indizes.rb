# frozen_string_literal: true

class AddVariableGroupEncryptionKeyIndizes < Gitlab::Database::Migration[2.1]
  INDEX_NAME_VARIABLES = 'index_ci_variables_on_group_encryption_key_id'
  INDEX_NAME_GROUP_VARIABLES = 'index_ci_group_variables_on_group_encryption_key_id'
  INDEX_NAME_JOB_VARIABLES = 'index_ci_job_variables_on_group_encryption_key_id'
  INDEX_NAME_PIPELINE_VARIABLES = 'index_ci_pipeline_variables_on_group_encryption_key_id'
  INDEX_NAME_PIPELINE_SCHEDULE_VARIABLES = 'index_ci_pipeline_schedule_variables_on_group_encryption_key_id'

  disable_ddl_transaction!

  def up
    add_concurrent_index :ci_variables,
      :group_encryption_key_id,
      name: INDEX_NAME_VARIABLES
    add_concurrent_index :ci_group_variables,
      :group_encryption_key_id,
      name: INDEX_NAME_GROUP_VARIABLES
    add_concurrent_index :ci_job_variables,
      :group_encryption_key_id,
      name: INDEX_NAME_JOB_VARIABLES
    add_concurrent_index :ci_pipeline_variables,
      :group_encryption_key_id,
      name: INDEX_NAME_PIPELINE_VARIABLES
    add_concurrent_index :ci_pipeline_schedule_variables,
      :group_encryption_key_id,
      name: INDEX_NAME_PIPELINE_SCHEDULE_VARIABLES
  end

  def down
    remove_concurrent_index_by_name :ci_variables, INDEX_NAME_VARIABLES
    remove_concurrent_index_by_name :ci_group_variables, INDEX_NAME_GROUP_VARIABLES
    remove_concurrent_index_by_name :ci_job_variables, INDEX_NAME_JOB_VARIABLES
    remove_concurrent_index_by_name :ci_pipeline_variables, INDEX_NAME_PIPELINE_VARIABLES
    remove_concurrent_index_by_name :ci_pipeline_schedule_variables, INDEX_NAME_PIPELINE_SCHEDULE_VARIABLES
  end
end
