# frozen_string_literal: true

class AddUniqueIndexOnIssueIdAndLinkToIssuableResourceLinks < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!
  milestone '16.7'

  INDEX_NAME = 'index_unique_issue_id_and_link'

  def up
    add_concurrent_index :issuable_resource_links, [:issue_id, :link], name: INDEX_NAME, unique: true
  end

  def down
    remove_concurrent_index_by_name :issuable_resource_links, INDEX_NAME
  end
end
