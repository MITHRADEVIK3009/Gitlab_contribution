# frozen_string_literal: true

module Packages
  module Cargo
    class Package < Packages::Package
      self.allow_legacy_sti_class = true

      has_one :cargo_metadatum, inverse_of: :package, class_name: 'Packages::Cargo::Metadatum'

      validates :version, format: {
        with: Gitlab::Regex.semver_regex,
        message: Gitlab::Regex.semver_regex_message
      }

      validates :name, format: {
        with: Gitlab::Regex.cargo_package_name_regex,
        message: 'must be a valid cargo package name'
      }

      validate :cargo_reserved_name

      scope :with_normalized_cargo_name, ->(name) do
        where(
          "LOWER(translate(name, '_', '-')) = ?",
          name.downcase.tr('_', '-')
        )
      end

      def cargo_reserved_name
        return unless name.present?

        if %w[
          nul con prn aux com1 com2 com3 com4 com5 com6 com7 com8 com9
          lpt1 lpt2 lpt3 lpt4 lpt5 lpt6 lpt7 lpt8 lpt9
        ].include?(name.downcase)
          errors.add(:name, _("is reserved and cannot be used"))
        end
      end

      def normalized_cargo_name
        name.gsub(/#{Gitlab::Regex::Packages::CARGO_NORMALIZED_NAME_REGEX_STRING}/o, '-').downcase
      end
    end
  end
end
