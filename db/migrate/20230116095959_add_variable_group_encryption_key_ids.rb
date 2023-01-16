# frozen_string_literal: true

class AddVariableGroupEncryptionKeyIds < Gitlab::Database::Migration[2.1]
  disable_ddl_transaction!

  def up
    with_lock_retries do
      add_column :ci_variables, :group_encryption_key_id, :bigint
    end
    with_lock_retries do
      add_column :ci_group_variables, :group_encryption_key_id, :bigint
    end
    with_lock_retries do
      add_column :ci_job_variables, :group_encryption_key_id, :bigint
    end
    with_lock_retries do
      add_column :ci_pipeline_variables, :group_encryption_key_id, :bigint
    end
    with_lock_retries do
      add_column :ci_pipeline_schedule_variables, :group_encryption_key_id, :bigint
    end
  end

  def down
    with_lock_retries do
      remove_column :ci_variables, :group_encryption_key_id
    end
    with_lock_retries do
      remove_column :ci_group_variables, :group_encryption_key_id
    end
    with_lock_retries do
      remove_column :ci_job_variables, :group_encryption_key_id
    end
    with_lock_retries do
      remove_column :ci_pipeline_variables, :group_encryption_key_id
    end
    with_lock_retries do
      remove_column :ci_pipeline_schedule_variables, :group_encryption_key_id
    end
  end
end
