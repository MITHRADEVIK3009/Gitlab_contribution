# frozen_string_literal: true

class AddMaxArtifactArchiveSizeBytes < Gitlab::Database::Migration[2.2]
  milestone '16.11'

  def change
    add_column :application_settings, :max_artifact_archive_size_bytes, :integer, default: 5.megabytes, null: false
  end
end
