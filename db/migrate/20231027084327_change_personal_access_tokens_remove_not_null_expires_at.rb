# frozen_string_literal: true

class ChangePersonalAccessTokensRemoveNotNullExpiresAt < Gitlab::Database::Migration[2.1]
  disable_ddl_transaction!

  def up
    remove_not_null_constraint :personal_access_tokens, :expires_at
  end

  def down
    # There may now be nulls in the table, so we cannot re-add the constraint here.
  end
end
