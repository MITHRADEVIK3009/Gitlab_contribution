# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class AddAccessGrantReasonToMember < Gitlab::Database::Migration[2.2]
  milestone '17.9'
  disable_ddl_transaction!

  def up
    with_lock_retries do
      add_column :members, :access_grant_reason, :text, if_not_exists: true
    end

    add_text_limit :members, :access_grant_reason, 512
  end

  def down
    with_lock_retries do
      remove_column :members, :access_grant_reason, if_exists: true
    end
  end
end
