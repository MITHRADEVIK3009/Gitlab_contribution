# frozen_string_literal: true

module Packages
  module Conan
    class MetadataExtractionService
      def initialize(package, file)
        @package = package
        @file = file
      end

      def execute
        write_metadata(extract_metadata_info)
      end

      private

      attr_reader :package, :file, :settings

      def extract_metadata_info
        settings = {}
        conan_info_metadata = File.read(file)
        settings_section = extract_settings(conan_info_metadata, '[settings]', '[requires]')

        return settings if settings_section.nil?

        settings_section.each_line do |line|
          next if line.empty?

          key, value = line.split('=', 2).map(&:strip)
          settings[key] = value
        end

        settings
      end

      def extract_settings(conan_info, start_index, end_of_index)
        start_index = conan_info.index(start_index)
        return if start_index.nil?

        end_index = conan_info.index(end_of_index, start_index)
        end_index ||= conan_info.length
        conan_info[start_index...end_index]
      end

      def write_metadata(settings)
        metadatum.update!(
          os: settings['os'],
          architecture: settings['arch'],
          build_type: settings['build_type'],
          compiler: settings['compiler'],
          compiler_libcxx: settings['compiler.libcxx'],
          compiler_version: settings['compiler.version']
        )
      end

      def metadatum
        # rubocop: disable CodeReuse/ActiveRecord -- safe_find_or_create_by! was originally called here.
        # We merely switched to `find_or_create_by!`
        Packages::Conan::Metadatum.find_or_create_by!(package: package)
        # rubocop: enable CodeReuse/ActiveRecord
      end
    end
  end
end
