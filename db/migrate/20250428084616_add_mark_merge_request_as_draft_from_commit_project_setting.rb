# frozen_string_literal: true

class AddMarkMergeRequestAsDraftFromCommitProjectSetting < Gitlab::Database::Migration[2.3]
  milestone '18.0'

  def change
    add_column :project_settings, :mark_merge_request_as_draft_from_commit, :boolean, null: false, default: true
  end
end
