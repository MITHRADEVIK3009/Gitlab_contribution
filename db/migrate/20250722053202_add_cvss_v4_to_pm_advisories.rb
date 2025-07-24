# frozen_string_literal: true

class AddCvssV4ToPmAdvisories < Gitlab::Database::Migration[2.3]
  milestone '18.3'

  disable_ddl_transaction!

  def up
    add_column :pm_advisories, :cvss_v4, :text, null: true
    add_text_limit :pm_advisories, :cvss_v4, 180, validate: false
  end

  def down
    remove_column :pm_advisories, :cvss_v4
  end
end
