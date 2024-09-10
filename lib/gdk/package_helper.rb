# frozen_string_literal: true

require 'fileutils'
require 'rubygems/package'
require 'zlib'
require 'net/http'
require 'uri'
require 'tmpdir'

require_relative '../gdk'

module GDK
  class PackageHelper
    API_V4_URL = 'https://gitlab.com/api/v4'

    attr_reader :package_name, :package_path, :package_version, :project_path, :upload_path, :download_path, :platform_specific, :project_id, :token

    def initialize(package:, project_id: ENV.fetch('CI_PROJECT_ID', '74823'), token: ENV.fetch('CI_JOB_TOKEN', ''))
      config = GDK::PackageConfig.project(package) { raise "Unknown package: #{package}" }

      @package_name = config[:package_name]
      @package_path = config[:package_path]
      @package_version = config[:package_version]
      @project_path = config[:project_path]
      @upload_path = config[:upload_path]
      @download_path = config[:download_path]
      @platform_specific = config[:platform_specific]
      @project_id = project_id
      @token = token
    end

    def create_package
      File.open(package_path, 'wb') do |file|
        Zlib::GzipWriter.wrap(file) do |gzip|
          Gem::Package::TarWriter.new(gzip) do |tar|
            upload_path.find do |path|
              next if path == upload_path

              if path.directory?
                tar.mkdir(path.to_s, path.stat.mode)
              else
                add_file_to_tar(tar, path)
              end
            end
          end
        end
      end

      GDK::Output.success("Package created at #{package_path}")
    rescue StandardError => e
      raise "Package creation failed: #{e.message}"
    end

    def upload_package
      create_package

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
      if platform_specific && !supported_os_arch?(os_arch_name)
        GDK::Output.info("Unsupported OS or architecture detected in #{os_arch_name}.
          To continue, please enable local compilation and then update by running `gdk config set #{formatted_package_name}.skip_compile false && gdk update`.
        ")
        return
      end

      return GDK::Output.success("No changes detected in #{project_path}, skipping package download and extraction.") if current_commit_sha == stored_commit_sha

      uri = URI.parse("#{API_V4_URL}/projects/#{project_id}/packages/generic/#{package_name}/#{package_version}/#{File.basename(package_path)}")

      GDK::Output.info("Downloading package from #{uri}")

      response = Net::HTTP.get_response(uri)

      raise "Download failed: #{response.body}" unless response.is_a?(Net::HTTPSuccess)

      File.write(package_path, response.body)
      GDK::Output.success("Package downloaded successfully to #{package_path}")
      extract_package

      store_commit_sha(current_commit_sha)
    end

    def extract_package
      download_path.mkpath

      Dir.mktmpdir do |tmp_dir|
        tmp_download_path = Pathname.new(tmp_dir)

        matching_entries = []

        File.open(package_path, 'rb') do |file|
          Zlib::GzipReader.wrap(file) do |gzip|
            Gem::Package::TarReader.new(gzip) do |tar|
              tar.each do |entry|
                matching_entries << extract_entry(entry, tmp_download_path) if should_extract_entry?(entry.full_name)
              end
            end
          end
        end

        raise "Extraction failed: No matching entries found in #{package_path}" unless matching_entries.any?

        copy_entries(tmp_download_path, download_path)

        GDK::Output.success("Package extracted successfully to #{download_path}")
        FileUtils.rm_f(package_path)
      end
    end

    private

    def add_file_to_tar(tar, file_path)
      stat = file_path.stat
      tar.add_file_simple(file_path.to_s, stat.mode, stat.size) do |io|
        io.write(file_path.binread)
        print '.'
      end
    end

    def copy_entries(source_dir, destination_dir)
      source_dir.find do |entry|
        next if entry.directory? && entry.find(&:file?).nil?

        destination_path = destination_dir.join(entry.relative_path_from(source_dir))

        FileUtils.mkdir_p(destination_path.dirname)
        FileUtils.cp_r(entry, destination_path, remove_destination: true)
      end
    end

    def current_commit_sha
      Shellout.new(%W[git -C #{project_path} rev-parse HEAD]).run
    end

    def extract_entry(entry, destination_path)
      return if entry.full_name.include?('..')

      target_path = destination_path.join(File.basename(entry.full_name))
      parent_dir = target_path.dirname

      if entry.directory?
        FileUtils.mkdir_p(parent_dir, mode: entry.header.mode)
        return
      end

      return unless entry.file?

      File.binwrite(target_path, entry.read)
      File.chmod(entry.header.mode, target_path)
    end

    def formatted_package_name
      package_name.gsub(/[^a-z0-9]+/i, '_')
    end

    def os_arch_name
      "#{GDK::Machine.platform}-#{GDK::Machine.architecture}"
    end

    def sha_file_path
      GDK.config.gdk_root.join('.cache', ".#{package_name.gsub(/[^a-z0-9]+/i, '_')}_commit_sha")
    end

    def should_extract_entry?(entry_name)
      return true unless platform_specific

      entry_name.include?(os_arch_name)
    end

    def store_commit_sha(commit_sha)
      File.write(sha_file_path, commit_sha)
    end

    def stored_commit_sha
      return nil unless File.exist?(sha_file_path)

      File.read(sha_file_path).chomp
    end

    def supported_os_arch?(os_arch_name)
      %w[darwin-arm64 linux-amd64].include?(os_arch_name)
    end
  end
end
