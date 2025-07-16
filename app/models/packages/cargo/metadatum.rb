# frozen_string_literal: true

module Packages
  module Cargo
    class Metadatum < ApplicationRecord
      self.primary_key = :package_id

      belongs_to :package, class_name: 'Packages::Cargo::Package', inverse_of: :cargo_metadatum
      belongs_to :project

      validates :package, presence: true
      validates :index_content,
        json_schema: { filename: 'cargo_package_index_content', detail_errors: true, size_limit: 64.kilobytes }
    end
  end
end
