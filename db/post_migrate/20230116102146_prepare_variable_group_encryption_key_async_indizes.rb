# frozen_string_literal: true

class PrepareVariableGroupEncryptionKeyAsyncIndizes < Gitlab::Database::Migration[2.1]
  INDEX_NAME_VARIABLES = 'index_ci_variables_on_group_encryption_key_id'
  INDEX_NAME_GROUP_VARIABLES = 'index_ci_group_variables_on_group_encryption_key_id'
  INDEX_NAME_JOB_VARIABLES = 'index_ci_job_variables_on_group_encryption_key_id'
  INDEX_NAME_PIPELINE_VARIABLES = 'index_ci_pipeline_variables_on_group_encryption_key_id'
  INDEX_NAME_PIPELINE_SCHEDULE_VARIABLES = 'index_ci_pipeline_schedule_variables_on_group_encryption_key_id'

  disable_ddl_transaction!

  # TODO: Index to be created synchronously in https://gitlab.com/gitlab-org/gitlab/-/issues/393287
  def up
    prepare_async_index :ci_variables,
      :group_encryption_key_id,
      name: INDEX_NAME_VARIABLES
    prepare_async_index :ci_group_variables,
      :group_encryption_key_id,
      name: INDEX_NAME_GROUP_VARIABLES
    prepare_async_index :ci_job_variables,
      :group_encryption_key_id,
      name: INDEX_NAME_JOB_VARIABLES
    prepare_async_index :ci_pipeline_variables,
      :group_encryption_key_id,
      name: INDEX_NAME_PIPELINE_VARIABLES
    prepare_async_index :ci_pipeline_schedule_variables,
      :group_encryption_key_id,
      name: INDEX_NAME_PIPELINE_SCHEDULE_VARIABLES
  end

  def down
    unprepare_async_index :ci_variables,
      :group_encryption_key_id,
      name: INDEX_NAME_VARIABLES
    unprepare_async_index :ci_group_variables,
      :group_encryption_key_id,
      name: INDEX_NAME_GROUP_VARIABLES
    unprepare_async_index :ci_job_variables,
      :group_encryption_key_id,
      name: INDEX_NAME_JOB_VARIABLES
    unprepare_async_index :ci_pipeline_variables,
      :group_encryption_key_id,
      name: INDEX_NAME_PIPELINE_VARIABLES
    unprepare_async_index :ci_pipeline_schedule_variables,
      :group_encryption_key_id,
      name: INDEX_NAME_PIPELINE_SCHEDULE_VARIABLES
  end
end
