# frozen_string_literal: true

class AddFieldToProjectCiCdSettings < Gitlab::Database::Migration[2.2]
  milestone '17.2'

  def change
    add_column :project_ci_cd_settings, :id_token_sub_claim_components, :string, array: true
  end
end
