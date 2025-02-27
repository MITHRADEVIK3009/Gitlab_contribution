# frozen_string_literal: true

module Packages
  module Conan
    class PackageFilesFinder < ::Packages::Conan::PackageFileFinder
      def initialize(package, params)
        super(package, nil, params)
      end

      def execute
        package_files
      end

      private

      def package_files
        filter_files(package.installable_package_files)
      end
    end
  end
end
