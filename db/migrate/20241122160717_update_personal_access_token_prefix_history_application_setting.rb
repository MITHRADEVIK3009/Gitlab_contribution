# frozen_string_literal: true

class UpdatePersonalAccessTokenPrefixHistoryApplicationSetting < Gitlab::Database::Migration[2.2]
  # Configure the `gitlab_schema` to perform data manipulation (DML).
  # Visit: https://docs.gitlab.com/ee/development/database/migrations_for_multiple_databases.html
  restrict_gitlab_migration gitlab_schema: :gitlab_main_clusterwide
  milestone '17.7'

  def up
    execute <<~SQL
      UPDATE "application_settings" SET "personal_access_token_prefix_history" = array_append(personal_access_token_prefix_history, personal_access_token_prefix)
    SQL
  end
end
