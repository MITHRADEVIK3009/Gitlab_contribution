# frozen_string_literal: true

# GitLab Development Kit CLI parser / executor
#
# This file is loaded by the 'gdk' command in the gem. This file is NOT
# part of the gitlab-development-kit gem so that we can iterate faster.

$LOAD_PATH.unshift(__dir__)

require 'pathname'
require 'securerandom'
require 'zeitwerk'

loader = Zeitwerk::Loader.new
loader.tag = File.basename(__FILE__, '.rb')
loader.inflector.inflect(
  {
    'gdk' => 'GDK',
    'http_helper' => 'HTTPHelper',
    'open_ldap' => 'OpenLDAP',
    'test_url' => 'TestURL'
  })
loader.push_dir(__dir__)
loader.setup

# GitLab Development Kit
module GDK
  StandardErrorWithMessage = Class.new(StandardError)
  HookCommandError = Class.new(StandardError)

  PROGNAME = 'gdk'
  MAKE = RUBY_PLATFORM.include?('bsd') ? 'gmake' : 'make'

  DIFFABLE_FILES = %w[
    clickhouse/config.d/data-paths.xml
    clickhouse/config.d/gdk.xml
    clickhouse/config.d/logger.xml
    clickhouse/config.d/openssl.xml
    clickhouse/config.d/user-directories.xml
    clickhouse/config.xml
    clickhouse/users.d/gdk.xml
    clickhouse/users.xml
    consul/config.json
    gdk.example.yml
    gitaly/gitaly.config.toml
    gitaly/praefect.config.toml
    gitlab-pages/gitlab-pages.conf
    gitlab-runner-config.toml
    gitlab-shell/config.yml
    gitlab/config/cable.yml
    gitlab/config/database.yml
    gitlab/config/gitlab.yml
    gitlab/config/puma.rb
    gitlab/config/redis.cache.yml
    gitlab/config/redis.queues.yml
    gitlab/config/redis.rate_limiting.yml
    gitlab/config/redis.repository_cache.yml
    gitlab/config/redis.sessions.yml
    gitlab/config/redis.shared_state.yml
    gitlab/config/redis.trace_chunks.yml
    gitlab/config/resque.yml
    gitlab/config/session_store.yml
    gitlab/config/vite.gdk.json
    gitlab/workhorse/config.toml
    nginx/conf/nginx.conf
    openssh/sshd_config
    pgbouncers/pgbouncer-replica-1.ini
    pgbouncers/pgbouncer-replica-2-1.ini
    pgbouncers/pgbouncer-replica-2-2.ini
    pgbouncers/pgbouncer-replica-2.ini
    pgbouncers/userlist.txt
    Procfile
    prometheus/prometheus.yml
    redis/redis.conf
    registry/config.yml
    support/makefiles/Makefile.config.mk
  ].freeze

  # Entry point for the GDK binary.
  #
  # Do not remove because we need to support that use case where a new GDK binary
  # calls older GDK code.
  def self.main
    Command.run(ARGV)
  end

  def self.config
    @config ||= GDK::Config.new
  end

  def self.puts_separator(msg = nil)
    GDK::Output.puts('-------------------------------------------------------')
    return unless msg

    GDK::Output.puts(msg)
    puts_separator
  end

  # Return the path to the GDK base path
  #
  # @return [Pathname] path to GDK base directory
  def self.root
    Pathname.new($gdk_root || Pathname.new(__dir__).parent) # rubocop:disable Style/GlobalVars
  end

  def self.make(*targets, env: {})
    sh = Shellout.new(MAKE, targets, chdir: GDK.root, env: env)
    sh.stream
    sh
  end
end
