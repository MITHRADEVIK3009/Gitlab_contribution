# frozen_string_literal: true

class CreateGroupEncryptionKeys < Gitlab::Database::Migration[2.1]
  def change
    create_table :ci_group_encryption_keys do |t|
      t.integer :group_id, null: false, index: true
      t.binary :encrypted_secret
      t.binary :encrypted_secret_iv
      t.datetime_with_timezone :created_at, null: false
    end

    add_column :ci_variables, :group_encryption_key_id, :bigint
    add_column :ci_group_variables, :group_encryption_key_id, :bigint
    add_column :ci_job_variables, :group_encryption_key_id, :bigint
    add_column :ci_pipeline_variables, :group_encryption_key_id, :bigint
    add_column :ci_pipeline_schedule_variables, :group_encryption_key_id, :bigint
  end
end
