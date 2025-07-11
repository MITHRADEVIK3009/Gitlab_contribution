#!/usr/bin/env ruby
#
# frozen_string_literal: true

require_relative '../../lib/gdk'

class SendTelemetry
  GDK_ROOT_DIR = ENV.fetch('GDK_ROOT_DIR', '/projects/gitlab-development-kit').freeze
  GDK_SETUP_FLAG_FILE = File.join(GDK_ROOT_DIR, '.cache', '.gdk_setup_complete').freeze
  GDK_TELEMETRY_FLAG_FILE = File.join(GDK_ROOT_DIR, '.cache', '.gdk_setup_telemetry_sent').freeze

  def run
    success, duration = last_run_status

    return if telemetry_sent?

    send_telemetry(success, duration) if allow_sending_telemetry?
    FileUtils.touch(GDK_TELEMETRY_FLAG_FILE)
  end

  private

  def send_telemetry(success, duration)
    GDK::Telemetry.send_telemetry(success, 'setup-workspace', duration: duration)
    GDK::Telemetry.flush_events
  end

  def allow_sending_telemetry?
    GDK.config.telemetry.enabled
  end

  def last_run_status
    return false, nil unless File.exist?(GDK_SETUP_FLAG_FILE)

    seconds = File.read(GDK_SETUP_FLAG_FILE)
    return [false, nil] if seconds.empty?

    [true, seconds.to_i]
  end

  def telemetry_sent?
    return false unless File.exist?(GDK_TELEMETRY_FLAG_FILE)

    File.mtime(GDK_SETUP_FLAG_FILE) < File.mtime(GDK_TELEMETRY_FLAG_FILE)
  end
end

SendTelemetry.new.run if $PROGRAM_NAME == __FILE__
