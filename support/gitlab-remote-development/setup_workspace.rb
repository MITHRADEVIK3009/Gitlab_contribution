#!/usr/bin/env ruby
#
# frozen_string_literal: true

require 'socket'
require 'fileutils'
require_relative '../../lib/gdk'

class SetupWorkspace
  ROOT_DIR = '/projects/gitlab-development-kit'
  WORKSPACE_DIR_NAME = ENV.fetch('WORKSPACE_DIR_NAME') { File.join(Dir.home, 'workspace') }.freeze
  BOOTSTRAPPED_GDK_DIR = ENV.fetch('BOOTSTRAPPED_GDK_DIR') { File.join(WORKSPACE_DIR_NAME, 'gitlab-development-kit') }.freeze
  GDK_SETUP_FLAG_FILE = File.join(ROOT_DIR, '.cache', '.gdk_setup_complete').freeze
  BOOTSTRAP_SHELL_SCRIPT = "support/gitlab-remote-development/remote-development-gdk-bootstrap.sh"

  def initialize
    @hostname = Socket.gethostname
    @ip_address = Socket.ip_address_list.find(&:ipv4_private?)&.ip_address
    port = ENV.find { |key, _| key.include?('SERVICE_PORT_GDK') }&.last
    @url = ENV.fetch('GL_WORKSPACE_DOMAIN_TEMPLATE', '').gsub('${PORT}', port.to_s)
  end

  def run
    return GDK::Output.info(%(Nothing to do as we're not a GitLab Workspace.\n\n)) unless gitlab_workspace_context?

    if bootstrap_needed?
      FileUtils.cp(File.join(BOOTSTRAPPED_GDK_DIR, 'gdk.yml'), ROOT_DIR)
      configure_telemetry
      success, duration = execute_bootstrap
      create_flag_file if success
      configure_license
      send_telemetry(success, duration) if allow_sending_telemetry?
    else
      GDK::Output.info("#{GDK_SETUP_FLAG_FILE} exists, GDK has already been bootstrapped.\n\nRemove the #{GDK_SETUP_FLAG_FILE} to re-bootstrap.")
    end
  end

  private

  def gitlab_workspace_context?
    ENV.key?('GL_WORKSPACE_DOMAIN_TEMPLATE') && Dir.exist?(ROOT_DIR)
  end

  def bootstrap_needed?
    !File.exist?(GDK_SETUP_FLAG_FILE)
  end

  def execute_bootstrap
    start = Process.clock_gettime(Process::CLOCK_MONOTONIC)
    configure_gdk

    # Instead GDK::Shellout use Process.spawn to let the process reuse the interactive TTY.
    # This is cructial to run command like `gdk update` in parallel.
    pid = Process.spawn(BOOTSTRAP_SHELL_SCRIPT, chdir: ROOT_DIR)
    success = Process::Status.wait(pid).success?

    duration = Process.clock_gettime(Process::CLOCK_MONOTONIC) - start

    [success, duration]
  end

  def allow_sending_telemetry?
    GDK.config.telemetry.enabled
  end

  def configure_gdk
    workspace_defaults = {
      'listen_address' => @ip_address.to_s,
      'gitlab.rails.hostname' => @url.to_s,
      'gitlab_shell.skip_setup' => true,
      'gitaly.skip_setup' => true,
      'vite.enabled' => true,
      'vite.hot_module_reloading' => false,
      'webpack.enabled' => false,
      'telemetry.environment' => 'remote-development'
    }

    GDK.config.bury_multiple!(workspace_defaults)

    config_to_merge = environment_config

    if config_to_merge
      begin
        GDK.config.bury_hash!(config_to_merge)
        GDK.config.validate!
        GDK::Services.enabled.each(&:validate!)
      rescue StandardError => e
        GDK::Output.warn("Failed to apply GDK_CONFIG environment variable: #{e.message}")
      end
    end

    GDK.config.save_yaml!
  end

  def configure_license
    return GDK::Output.info('If you need Premium / Ultimate Features, please consider adding your license manually.') unless ENV['GITLAB_ACTIVATION_CODE']

    task = GDK::Execute::Rake.new("gitlab:license:load[verbose]")
    # TODO: Once we have Workspace specific documentation, add a doc link.
    raise GDK::UserInteractionRequired, 'Please add your Premium / Ultimate license manually' unless task.execute_in_gitlab(display_output: true).success?

    GDK::Output.success('License Activation Code set up.')
  end

  def configure_telemetry
    answer = 'y' if GDK::Telemetry.team_member?
    answer ||= GDK::Output.prompt(GDK::Telemetry::PROMPT_TEXT)
    GDK::Telemetry.update_settings(answer)
  end

  def send_telemetry(success, duration)
    GDK::Telemetry.send_telemetry(success, 'setup-workspace', duration: duration)
    GDK::Telemetry.flush_events
  end

  def create_flag_file
    FileUtils.mkdir_p(File.dirname(GDK_SETUP_FLAG_FILE))
    FileUtils.touch(GDK_SETUP_FLAG_FILE)
    GDK::Output.success("You can access your GDK here: https://#{@url}")
  end

  def environment_config
    config_env = ENV.fetch('GDK_CONFIG', nil)
    return unless config_env

    if config_env.strip.start_with?('{')
      JSON.parse(config_env)
    else
      YAML.safe_load(config_env)
    end
  rescue StandardError
    GDK::Output.warn('Failed to parse GDK_CONFIG environment variable. Expected JSON or YAML.')
  end
end

SetupWorkspace.new.run if $PROGRAM_NAME == __FILE__
