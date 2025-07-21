# frozen_string_literal: true

module Packages
  module Cargo
    class Package < Packages::Package
      RESERVED_NAMES = %w[
        nul con prn aux com1 com2 com3 com4 com5 com6 com7 com8 com9
        lpt1 lpt2 lpt3 lpt4 lpt5 lpt6 lpt7 lpt8 lpt9
      ].freeze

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
      validate :cargo_package_version_already_taken

      scope :with_normalized_cargo_name, ->(name) do
        where(
          "LOWER(translate(name, '_', '-')) = ?",
          name.downcase.tr('_', '-')
        )
      end

      scope :with_normalized_cargo_version, ->(version) do
        normalized = version.sub(/\+.*\z/, '') if version
        where("split_part(version, '+', 1) = ?", normalized)
      end

      def self.cargo_package_already_taken?(project_id, package_name, package_version)
        Packages::Cargo::Package
          .with_normalized_cargo_name(package_name)
          .with_normalized_cargo_version(package_version)
          .not_pending_destruction
          .where(project_id: project_id)
          .exists?
      end

      def cargo_reserved_name
        return unless name.present?

        errors.add(:name, _('is reserved and cannot be used')) if RESERVED_NAMES.include?(name.downcase)
      end

      def cargo_package_version_already_taken
        return unless project && name && version
        return unless self.class.cargo_package_already_taken?(project_id, name, version)

        errors.add(:base, _('Package already exists'))
      end
    end
  end
end
