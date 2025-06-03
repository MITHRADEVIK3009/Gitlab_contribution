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
      validate :cargo_package_name_already_taken
      validate :cargo_package_version_already_taken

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

      def cargo_package_name_already_taken
        return unless project && name
        return unless project&.package_already_taken?(name, version, package_type: :cargo)

        errors.add(:base, _('Package already exists'))
      end

      # Cargo doesn't treat versions with build metadata specially.
      def cargo_package_version_already_taken
        return unless project && name && version
        return unless project&.package_already_taken?(name, version.sub(/\+.*\z/, ''), package_type: :cargo)

        errors.add(:base, _('Package version already exists'))
      end
    end
  end
end
