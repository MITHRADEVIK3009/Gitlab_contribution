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
        filter_files(package.installable_package_files)
      end
    end
  end
end
