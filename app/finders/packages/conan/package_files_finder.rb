# frozen_string_literal: true

module Packages
  module Conan
    class PackageFilesFinder < ::Packages::Conan::PackageFileFinder
      extend ::Gitlab::Utils::Override

      def initialize(package, params)
        super(package, nil, params)
      end

      override :execute
      def execute
        package_files
      end

      private

      override :package_files
      def package_files
        # if pluck is removed or changed, also update spec/support/finder_collection_allowlist.yml
        filter_files(package.installable_package_files).pluck_file_names
      end
    end
  end
end
