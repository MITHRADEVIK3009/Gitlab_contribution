# frozen_string_literal: true

module Packages
  module Conan
    class MetadataExtractionService
      ExtractionError = Class.new(StandardError)

      def initialize(package_file)
        @package_file = package_file
        @conaninfo = {}
      end

      def execute
        extract_metadata_info
        write_metadata
      end

      private

      attr_reader :package_file
      attr_accessor :conaninfo

      def extract_metadata_info
        if package_file.size > ::Packages::Conan::PackageReference::MAX_INFO_SIZE
          raise ExtractionError,
            'conaninfo.txt file too large'
        end

        package_file.file.use_open_file(unlink_early: false) do |file|
          content = file.read(::Packages::Conan::PackageReference::MAX_INFO_SIZE)
          @conaninfo = parse_conaninfo_content(content)
        rescue StandardError => e
          raise ExtractionError, "Error while parsing conaninfo.txt: #{e.message}"
        end
      end

      def parse_conaninfo_content(content)
        result = {}
        current_section = nil
        current_data = nil

        content.each_line do |line|
          line = line.strip
          next if line.empty?

          if section_header?(line)
            result[current_section] = current_data if current_section && !current_data.nil?
            current_section = extract_section_name(line)
            current_data = nil
          elsif current_section
            current_data = process_section_line(current_section, line, current_data)
          end
        end
        result[current_section] = current_data if current_section && !current_data.nil?
        result
      end

      def section_header?(line)
        if line.include?('[') || line.include?(']')
          return true if line.match?(/^\[([^\[\]]+)\]$/)

          raise ExtractionError, "Invalid section header: #{line}"

        end

        false
      end

      def extract_section_name(line)
        line[1..-2].strip
      end

      def process_section_line(section, line, data)
        return line if section == "recipe_hash"
        return process_key_value_line(line, data) if line.include?('=')

        process_array_line(line, data)
      end

      def process_key_value_line(line, data)
        data = {} if data.nil?
        key, value = line.split('=', 2).map(&:strip)
        data[key] = value
        data
      end

      def process_array_line(line, data)
        data = [] if data.nil?
        data << line
      end

      def write_metadata
        package_reference.info = conaninfo
        package_reference.save!
      end

      def package_reference
        package_file.conan_file_metadatum.package_reference
      end
    end
  end
end
