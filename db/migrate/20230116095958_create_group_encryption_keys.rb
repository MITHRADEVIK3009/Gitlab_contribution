# frozen_string_literal: true

class CreateGroupEncryptionKeys < Gitlab::Database::Migration[2.1]
  def change
    create_table :ci_group_encryption_keys do |t|
      t.datetime_with_timezone :created_at, null: false
      t.integer :group_id, null: false, index: true
      t.binary :encrypted_secret
      t.binary :encrypted_secret_iv
    end
  end
end
