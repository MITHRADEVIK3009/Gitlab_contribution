# frozen_string_literal: true

module Packages
  module Conan
    class PackageFileFinder < ::Packages::PackageFileFinder
      private

      def package_files
        files = super
        files = filter_files_by_attribute(files, :conan_file_type, :conan_file_type)
        filter_files_by_attribute(files, :conan_package_reference, :conan_package_reference)
      end

      def filter_files_by_attribute(files, attribute, filter_method)
        return files unless params[attribute]

        filters = {
          conan_file_type: :with_conan_file_type,
          conan_package_reference: :with_conan_package_reference
        }
        files.method(filters[filter_method]).call(params[attribute])
      end
    end
  end
end
