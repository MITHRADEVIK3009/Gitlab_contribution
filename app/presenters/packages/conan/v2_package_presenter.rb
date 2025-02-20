# frozen_string_literal: true

module Packages
  module Conan
    class V2PackagePresenter
      def initialize(package, params = {})
        @package = package
        @params = params
      end

      def recipe_files
        files = ::Packages::Conan::PackageFilesFinder.new(package,
          { conan_file_type: :recipe_file, recipe_revision: params[:recipe_revision] }).execute!

        { files: format_files(files) }
      end

      private

      attr_reader :params, :package

      def format_files(files)
        files.filter_map { |file| { file.file_name => {} } }
      end
    end
  end
end
