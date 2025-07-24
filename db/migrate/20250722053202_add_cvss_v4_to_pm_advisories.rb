# frozen_string_literal: true

class AddCvssV4ToPmAdvisories < Gitlab::Database::Migration[2.3]
  milestone '18.3'

  def change
    add_column :pm_advisories, :cvss_v4, :text, null: true
    add_check_constraint :pm_advisories, 'char_length(cvss_v4) <= 180'
  end
end