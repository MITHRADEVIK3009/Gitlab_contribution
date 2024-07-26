# frozen_string_literal: true

module Packages
  module Conan
    class CreatePackageFileService
      CONANINFO_TXT = 'conaninfo.txt'

      attr_reader :package, :file, :params

      def initialize(package, file, params)
        @package = package
        @file = file
        @params = params
      end

      def execute
        perform_worker_async if conaninfo_file?

        package_file = package.package_files.build(
          file: file,
          size: params['file.size'],
          file_name: params[:file_name],
          file_sha1: params['file.sha1'],
          file_md5: params['file.md5'],
          conan_file_metadatum_attributes: {
            recipe_revision: params[:recipe_revision],
            package_revision: params[:package_revision],
            conan_package_reference: params[:conan_package_reference],
            conan_file_type: params[:conan_file_type]
          }
        )

        if params[:build].present?
          package_file.package_file_build_infos << package_file.package_file_build_infos.build(pipeline: params[:build].pipeline)
        end

        package_file.save!
        package_file
      end

      private

      def perform_worker_async
        ::Packages::Conan::ProcessPackageFileWorker.perform_async(package, file)
      end

      def conaninfo_file?
        params[:file_name] == CONANINFO_TXT
      end
    end
  end
end
