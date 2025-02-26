# frozen_string_literal: true

module Packages
  module Conan
    class MetadataExtractionService
      ExtractionError = Class.new(StandardError)

      SECTION_HEADER_REGEX = /^\[\w{1,50}\]$/
      RECIPE_HASH_SECTION = 'recipe_hash'

      def initialize(package_file)
        @package_file = package_file
      end

      def execute
        if package_file.size > ::Packages::Conan::PackageReference::MAX_INFO_SIZE
          raise ExtractionError, 'conaninfo.txt file too large'
        end

        package_reference.update!(info: parse_conaninfo_content)
        ServiceResponse.success
      end

      private

      attr_reader :package_file

      def parse_conaninfo_content
        package_file.file.use_open_file(unlink_early: false) do |open_file|
          result = {}
          current_section = current_data = nil

          File.open(open_file.file_path).each do |line|
            line = line.strip
            next if line.empty?

            section_name = section_name_from(line)

            if section_name
              result[current_section] = current_data if current_section && current_data
              current_section = section_name
              current_data = nil
            elsif current_section
              if section_name == RECIPE_HASH_SECTION && !current_data
                raise ExtractionError,
                  'The recipe_hash section cannot have multiple lines.'
              end

              current_data = process_section_line(current_section, line, current_data)
            end
          end
          result[current_section] = current_data if current_section && current_data
          result
        end
      rescue StandardError => e
        raise ExtractionError, "Error while parsing conaninfo.txt: #{e.message}"
      end

      def section_name_from(line)
        line.match(SECTION_HEADER_REGEX)&.captures&.first
      end

      def process_section_line(section, line, data)
        return line if section == RECIPE_HASH_SECTION
        return process_key_value_line(line, data) if line.include?('=')

        process_array_line(line, data)
      end

      def process_key_value_line(line, data)
        data ||= {}
        key, value = line.split('=', 2).map(&:strip)
        data[key] = value
        data
      end

      def process_array_line(line, data)
        data ||= []
        data << line
      end

      def package_reference
        package_file.conan_file_metadatum.package_reference
      end
    end
  end
end
