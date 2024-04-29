# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class AddServiceIdFieldToJiraTrackerData < Gitlab::Database::Migration[2.2]
  milestone '17.0'

  def change
    add_column :jira_tracker_data, :service_ids,
      :text,
      array: true,
      default: [],
      null: false
  end
end
