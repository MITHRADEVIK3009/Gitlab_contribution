# frozen_string_literal: true

module Packages
  module Cargo
    class Package < Packages::Package
      self.allow_legacy_sti_class = true

      has_one :cargo_metadatum, inverse_of: :package, class_name: 'Packages::Cargo::Metadatum'
    end
  end
end
