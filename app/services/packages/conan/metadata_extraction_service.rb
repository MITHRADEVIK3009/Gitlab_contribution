# frozen_string_literal: true

module Packages
  module Conan
    class MetadataExtractionService
      ExtractionError = Class.new(StandardError)
      InvalidSectionError = Class.new(StandardError)

      SECTION_HEADER_REGEX = /^\[([^\[\]]+)\]$/

      def initialize(package_file)
        @package_file = package_file
      end

      def execute
        package_reference.update!(info: extract_metadata_info)
        ServiceResponse.success
      end

      private

      attr_reader :package_file

      def extract_metadata_info
        if package_file.size > ::Packages::Conan::PackageReference::MAX_INFO_SIZE
          raise ExtractionError,
            'conaninfo.txt file too large'
        end

        parse_conaninfo_content
      end

      def parse_conaninfo_content
        package_file.file.open do |stream|
          result = {}
          current_section = nil
          current_data = nil

          stream.each_line do |line|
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
      rescue StandardError => e
        raise ExtractionError, "Error while parsing conaninfo.txt: #{e.message}"
      end

      def section_header?(line)
        return false unless line.include?('[') || line.include?(']')
        return true if SECTION_HEADER_REGEX.match?(line)

        raise InvalidSectionError, "Invalid section header: #{line}"
      end

      def extract_section_name(line)
        line[1..-2].strip
      end

      def process_section_line(section, line, data)
        return line if section == 'recipe_hash'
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

      def package_reference
        package_file.conan_file_metadatum.package_reference
      end
    end
  end
end
