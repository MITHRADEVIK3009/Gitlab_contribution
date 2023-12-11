# frozen_string_literal: true

class DeleteDuplicateIssuableResourceLinks < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!
  restrict_gitlab_migration gitlab_schema: :gitlab_main
  milestone '16.7'

  class IssuableResourceLink < MigrationRecord
    self.table_name = 'issuable_resource_links'
  end

  def up
    IssuableResourceLink
      .select(:issue_id, :link)
      .group(:issue_id, :link)
      .having('count(*) > 1')
      .each do |dup|
        ids = IssuableResourceLink
          .select(:id)
          .where(issue_id: dup.issue_id, link: dup.link)
          .order(:created_at)
          .pluck(:id)

        ids.pop
        IssuableResourceLink.delete(ids)
      end
  end
end
