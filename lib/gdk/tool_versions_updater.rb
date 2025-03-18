# frozen_string_literal: true

module GDK
  class ToolVersionsUpdater
    COMBINED_TOOL_VERSIONS_FILE = '.combined-tool-versions'

    def self.enabled_services
      @enabled_services ||= (GDK::Services.enabled + GDK::Services.legacy.select(&:enabled?)).map(&:name)
    end

    def run
      return skip_message unless should_update?

      tool_versions = collect_tool_versions
      write_combined_file(tool_versions)
      install_tools
    ensure
      cleanup
    end

    private

    def should_update?
      GDK.config.mise.enabled? || !GDK.config.asdf.opt_out?
    end

    def skip_message
      GDK::Output.info('Skipping tool versions update since neither mise nor asdf is enabled')
    end

    def collect_tool_versions
      git_fetch_version_files

      # Get all service names in the enabled list and include the required ones that are missing.
      service_names = self.class.enabled_services
      service_names.push('gitlab', 'gitlab-shell')

      services = []
      service_names.each do |name|
        config_key = name.tr('-', '_')
        repo_url = GDK.config.repositories[config_key]

        services << [name, repo_url, config_key] if repo_url
      end

      GDK::Output.info("Found #{services.size} services with repositories")

      threads = services.map do |name, repo_url, config_key|
        Thread.new do
          config = GDK.config[config_key]
          version = get_version(config)

          Thread.current[:tools] = fetch_service_tool_versions(name, repo_url, version)
        end
      end

      service_tool_versions = threads
                              .flat_map { |thread| thread.join[:tools] }
                              .select { |x| x }
                              .group_by(&:first)
                              .transform_values { |x| x.flat_map(&:last).uniq }

      service_tool_versions.merge(root_tool_versions) do |_tool_name, versions_from_services, versions_from_root|
        (versions_from_services + versions_from_root).uniq
      end
    end

    def root_tool_versions
      path = GDK.root.join('.tool-versions')

      parse_tool_versions(File.read(path))
        .group_by(&:first)
        .transform_values { |x| x.map(&:last) }
    end

    def get_version(config)
      return 'main' unless config
      return config.__version if config.respond_to?(:__version) && config.__version
      return config.default_branch if config.respond_to?(:default_branch) && config.default_branch

      'main'
    end

    def git_fetch_version_files
      branch = GDK.config.gitlab.default_branch
      GDK::Shellout.new("git fetch origin #{branch}", chdir: GDK.config.gitlab.dir).execute
      GDK::Shellout.new("git checkout origin/#{branch} -- '*_VERSION'", chdir: GDK.config.gitlab.dir).execute
    end

    def http_get(url)
      uri = URI.parse(url)
      response = Net::HTTP.get_response(uri)

      return nil unless response.is_a?(Net::HTTPSuccess)

      response.body
    end

    def parse_tool_versions(content)
      content.each_line.flat_map do |line|
        line = line.strip
        next [] if line.empty? || line.start_with?('#')

        line = line.split('#', 2).first.strip

        tool, *version_numbers = line.split
        version_numbers.map { |version| [tool, version] }
      end
    end

    def fetch_service_tool_versions(name, repo_url, version_or_branch)
      path = repo_url.sub('.git', '')
      url = "#{path}/-/raw/#{version_or_branch}/.tool-versions"

      response = http_get(url)

      if response.nil?
        GDK::Output.debug("Failed to fetch .tool-versions for '#{name}' from #{repo_url}")
        return nil
      end

      parse_tool_versions(response)
    end

    def write_combined_file(tool_versions)
      combined_content = tool_versions.filter_map do |tool, versions|
        # TODO: Skipping Ruby versions due to Bundler conflicts during installation.
        # See https://gitlab.com/gitlab-org/gitlab-development-kit/-/issues/2474 for more details.
        next nil if tool == 'ruby'

        "#{tool} #{versions.join(' ')}"
      end.join("\n").concat("\n")

      File.write(COMBINED_TOOL_VERSIONS_FILE, combined_content)
      GDK::Output.debug("Combined tool versions content:\n#{combined_content}")
    end

    def build_install_command(combined_file_path)
      env_vars = {}

      if GDK.config.mise.enabled?
        env_vars['MISE_OVERRIDE_TOOL_VERSIONS_FILENAMES'] = combined_file_path
        command = 'mise install -y'
      else
        env_vars['ASDF_DEFAULT_TOOL_VERSIONS_FILENAME'] = combined_file_path
        command = 'asdf install'
      end

      [command, env_vars]
    end

    def install_tools
      command, env_vars = build_install_command(COMBINED_TOOL_VERSIONS_FILE)
      GDK::Shellout.new(command, env: env_vars, chdir: GDK.root).execute
      GDK::Output.success('Successfully updated tool versions!')
    rescue StandardError => e
      GDK::Output.error("Failed to update tool versions: #{e.message}")
    end

    def cleanup
      FileUtils.rm_f(COMBINED_TOOL_VERSIONS_FILE)
    end
  end
end
