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

      validates :normalized_name,
        presence: true,
        length: { maximum: 64 },
        format: { with: /\A[a-z0-9-]+\z/,
                  message: 'must contain only lowercase letters, numbers, and hyphens' }

      validates :normalized_version,
        presence: true,
        length: { maximum: 255 },
        format: { with: Gitlab::Regex.semver_regex, message: 'must be a valid semantic version' }

      validates :project_id, uniqueness: {
        scope: [:normalized_name, :normalized_version],
        message: 'already has a package with this normalized name and version'
      }

      before_validation :set_normalized_values

      private

      def set_normalized_values
        self.normalized_name = normalize_package_name if package&.name
        self.normalized_version = normalize_package_version if package&.version
      end

      def normalize_package_name
        return unless package&.name

        package.name.downcase.tr('_', '-')
      end

      def normalize_package_version
        return unless package&.version

        package.version.sub(/\+.*\z/, '')
      end
    end
  end
end
