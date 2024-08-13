# frozen_string_literal: true

require 'fileutils'
require 'rubygems/package'
require 'zlib'
require 'net/http'
require 'uri'

module GDK
  class PackageHelpers
    API_V4_URL = 'https://gitlab.com/api/v4'

    attr_reader :bin_path, :package_path, :package_name, :package_version, :project_path, :project_id, :token

    def initialize(options = {})
      options = options_from_env.merge(options)

      @bin_path = options.fetch(:bin_path)
      @package_path = options.fetch(:package_path)
      @package_name = options.fetch(:package_name)
      @package_version = options.fetch(:package_version)
      @project_path = options.fetch(:project_path)
      @project_id = options.fetch(:project_id)
      @token = options.fetch(:token)
    end

    def create_package
      File.open(package_path, 'wb') do |file|
        Zlib::GzipWriter.wrap(file) do |gzip|
          Gem::Package::TarWriter.new(gzip) do |tar|
            Dir.glob(File.join(bin_path, '**/*')).each do |file_path|
              add_file_to_tar(tar, file_path)
            end
          end
        end
      end

      GDK::Output.success("Package created at #{package_path}")
    end

    def upload_package
      uri = URI.parse("#{API_V4_URL}/projects/#{project_id}/packages/generic/#{package_name}/#{package_version}/#{package_path}")
      request = Net::HTTP::Put.new(uri)
      request['JOB-TOKEN'] = token
      request.body = File.read(package_path)

      response = Net::HTTP.start(uri.hostname, uri.port, use_ssl: true) do |http|
        http.request(request)
      end

      raise "Upload failed: #{response.body}" unless response.is_a?(Net::HTTPSuccess)

      GDK::Output.success("Package uploaded successfully to #{uri}")
    end

    def download_package
      return GDK::Output.success("No changes detected in #{project_path}, skipping package download and extraction.") if current_commit_sha == stored_commit_sha

      uri = URI.parse("#{API_V4_URL}/projects/#{project_id}/packages/generic/#{package_name}/#{package_version}/#{File.basename(package_path)}")

      response = Net::HTTP.get_response(uri)

      raise "Download failed: #{response.body}" unless response.is_a?(Net::HTTPSuccess)

      File.write(package_path, response.body)
      GDK::Output.success("Package downloaded successfully to #{package_path}")

      store_commit_sha(current_commit_sha)
    end

    def extract_package
      FileUtils.mkdir_p(bin_path)

      File.open(package_path, 'rb') do |file|
        Zlib::GzipReader.wrap(file) do |gzip|
          Gem::Package::TarReader.new(gzip) do |tar|
            tar.each do |entry|
              extract_entry(entry)
            end
          end
        end
      end

      GDK::Output.success("Package extracted successfully to #{bin_path}")
      FileUtils.rm_f(package_path)
    end

    private

    def add_file_to_tar(tar, file_path)
      stat = File.stat(file_path)
      tar.add_file_simple(file_path, stat.mode, stat.size) do |io|
        io.write(File.binread(file_path))
        print '.'
      end
    end

    def current_commit_sha
      Dir.chdir(project_path) do
        `git log -n 1 --pretty=format:%H`
      end
    end

    def extract_entry(entry)
      entry_name = File.basename(entry.full_name)
      relative_path = File.join(bin_path, entry_name)

      FileUtils.rm_rf(relative_path)

      if entry.directory?
        FileUtils.mkdir_p(relative_path)
      else
        FileUtils.mkdir_p(File.dirname(relative_path))
        File.binwrite(relative_path, entry.read)
        File.chmod(entry.header.mode, relative_path)
      end
    end

    def options_from_env
      {
        bin_path: ENV.fetch('BIN_PATH', nil),
        package_path: ENV.fetch('PACKAGE_PATH', nil),
        package_name: ENV.fetch('PACKAGE_NAME', nil),
        package_version: ENV.fetch('PACKAGE_VERSION', nil),
        project_path: ENV.fetch('PROJECT_PATH', nil),
        project_id: ENV.fetch('CI_PROJECT_ID', '74823'),
        token: ENV.fetch('CI_JOB_TOKEN', '')
      }
    end

    def stored_commit_sha
      return nil unless File.exist?(sha_file_path)

      File.read(sha_file_path).chomp
    end

    def sha_file_path
      File.join('.cache', ".#{package_name.tr('-', '_')}_commit_sha")
    end

    def store_commit_sha(commit_sha)
      write_commit_sha(sha_file_path, commit_sha)
    end

    def write_commit_sha(file_path, commit_sha)
      File.write(file_path, commit_sha)
    end
  end
end
