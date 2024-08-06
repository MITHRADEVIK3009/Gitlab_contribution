# frozen_string_literal: true

module Packages
  module Conan
    class MetadataExtractionService
      def initialize(package_file)
        @package_file = package_file
        @settings = {}
      end

      def execute
        extract_metadata_info
        write_metadata
      rescue StandardError => e
        Gitlab::ErrorTracking.track_exception(e, class: self.class.name, package_id: package_file.package_id)
        nil
      end

      private

      attr_reader :package_file
      attr_accessor :settings

      def extract_metadata_info
        package_file.file.use_open_file(unlink_early: false) do |file|
          current_section = nil
          File.foreach(file.file_path) { |line| current_section = process_line(line.strip, current_section) }
        end
      end

      def process_line(line, current_section)
        if line.start_with?('[') && line.end_with?(']')
          current_section = line[1..-2]
        elsif line.include?('=') && current_section == 'settings'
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
        # rubocop: disable CodeReuse/ActiveRecord -- safe_find_or_create_by! was originally called here.
        # We merely switched to `find_or_create_by!`
        @metadatum ||= Packages::Conan::Metadatum.find_or_initialize_by(package: package_file.package)

        # rubocop: enable CodeReuse/ActiveRecord
      end
    end
  end
end
