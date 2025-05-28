# frozen_string_literal: true

module Packages
  module Cargo
    class Metadatum < ApplicationRecord
      self.primary_key = :package_id

      MAX_NAME_LENGTH = 64

      belongs_to :package, class_name: 'Packages::Cargo::Package', inverse_of: :cargo_metadatum
      belongs_to :project

      validates :package, presence: true

      validates :name, length: { maximum: MAX_NAME_LENGTH }
    end
  end
end
