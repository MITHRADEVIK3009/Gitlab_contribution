# frozen_string_literal: true

class AddVariableGroupEncryptionKeyFks < Gitlab::Database::Migration[2.1]
  disable_ddl_transaction!

  def up
    add_concurrent_index :ci_variables,
      :group_encryption_key_id,
      name: 'index_ci_variables_on_group_encryption_key_id'
    add_concurrent_index :ci_group_variables,
      :group_encryption_key_id,
      name: 'index_ci_group_variables_on_group_encryption_key_id'
    add_concurrent_index :ci_job_variables,
      :group_encryption_key_id,
      name: 'index_ci_job_variables_on_group_encryption_key_id'
    add_concurrent_index :ci_pipeline_variables,
      :group_encryption_key_id,
      name: 'index_ci_pipeline_variables_on_group_encryption_key_id'
    add_concurrent_index :ci_pipeline_schedule_variables,
      :group_encryption_key_id,
      name: 'index_ci_pipeline_schedule_variables_on_group_encryption_key_id'

    add_concurrent_foreign_key :ci_variables,
      :ci_group_encryption_keys,
      column: :group_encryption_key_id,
      on_delete: :nullify

    add_concurrent_foreign_key :ci_group_variables,
      :ci_group_encryption_keys,
      column: :group_encryption_key_id,
      on_delete: :nullify

    add_concurrent_foreign_key :ci_job_variables,
      :ci_group_encryption_keys,
      column: :group_encryption_key_id,
      on_delete: :nullify

    add_concurrent_foreign_key :ci_pipeline_variables,
      :ci_group_encryption_keys,
      column: :group_encryption_key_id,
      on_delete: :nullify

    add_concurrent_foreign_key :ci_pipeline_schedule_variables,
      :ci_group_encryption_keys,
      column: :group_encryption_key_id,
      on_delete: :nullify
  end

  def down
    with_lock_retries do
      remove_foreign_key :ci_variables, column: :group_encryption_key_id
      remove_foreign_key :ci_group_variables, column: :group_encryption_key_id
      remove_foreign_key :ci_job_variables, column: :group_encryption_key_id
      remove_foreign_key :ci_pipeline_variables, column: :group_encryption_key_id
      remove_foreign_key :ci_pipeline_schedule_variables, column: :group_encryption_key_id
    end

    remove_concurrent_index :ci_variables,
      :group_encryption_key_id,
      name: 'index_ci_variables_on_group_encryption_key_id'
    remove_concurrent_index :ci_group_variables,
      :group_encryption_key_id,
      name: 'index_ci_group_variables_on_group_encryption_key_id'
    remove_concurrent_index :ci_job_variables,
      :group_encryption_key_id,
      name: 'index_ci_job_variables_on_group_encryption_key_id'
    remove_concurrent_index :ci_pipeline_variables,
      :group_encryption_key_id,
      name: 'index_ci_pipeline_variables_on_group_encryption_key_id'
    remove_concurrent_index :ci_pipeline_schedule_variables,
      :group_encryption_key_id,
      name: 'index_ci_pipeline_schedule_variables_on_group_encryption_key_id'
  end
end
