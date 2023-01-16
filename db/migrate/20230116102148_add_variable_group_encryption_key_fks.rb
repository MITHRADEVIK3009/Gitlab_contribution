# frozen_string_literal: true

class AddVariableGroupEncryptionKeyFks < Gitlab::Database::Migration[2.1]
  disable_ddl_transaction!

  def up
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
    end
    with_lock_retries do
      remove_foreign_key :ci_group_variables, column: :group_encryption_key_id
    end
    with_lock_retries do
      remove_foreign_key :ci_job_variables, column: :group_encryption_key_id
    end
    with_lock_retries do
      remove_foreign_key :ci_pipeline_variables, column: :group_encryption_key_id
    end
    with_lock_retries do
      remove_foreign_key :ci_pipeline_schedule_variables, column: :group_encryption_key_id
    end
  end
end
