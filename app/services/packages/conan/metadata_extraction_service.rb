# frozen_string_literal: true

module Packages
  module Conan
    class MetadataExtractionService
      SETTINGS_SECTION = 'settings'
      CONANINFO_MAX_SIZE = 446.bytes
      def initialize(package_file)
        @package_file = package_file
        @settings = {}
      end

      def execute
        extract_metadata_info
        write_metadata
      rescue StandardError => e
        Gitlab::ErrorTracking.track_exception(e, class: self.class.name, package_id: package_file.package_id)
      end

      private

      attr_reader :package_file
      attr_accessor :settings

      def extract_metadata_info
        package_file.file.use_open_file(unlink_early: false) do |file|
          content = file.read(CONANINFO_MAX_SIZE)
          current_section = nil
          content.each_line do |line|
            current_section = process_line(line.strip, current_section)
          end
        end
      end

      def process_line(line, current_section)
        if line.start_with?('[') && line.end_with?(']')
          current_section = line[1..-2]
        elsif line.include?('=') && current_section == SETTINGS_SECTION
          key, value = line.split('=', 2).map(&:strip)
          settings[key] = value
        end

        current_section
      end

      def write_metadata
        metadatum.tap do |meta|
          meta.os = settings['os']
          meta.architecture = settings['arch']
          meta.build_type = settings['build_type']
          meta.compiler = settings['compiler']
          meta.compiler_libcxx = settings['compiler.libcxx']
          meta.compiler_version = settings['compiler.version']
          meta.save!
        end
      rescue ActiveRecord::RecordInvalid => e
        Gitlab::ErrorTracking.track_exception(e)
      end

      def metadatum
        @metadatum ||= package_file.package.conan_metadatum
      end
    end
  end
end
