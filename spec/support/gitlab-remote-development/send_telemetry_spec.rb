# frozen_string_literal: true

require_relative '../../../support/gitlab-remote-development/send_telemetry'

RSpec.describe SendTelemetry do
  include ShelloutHelper

  let(:success) { true }
  let(:duration) { 10 }
  let(:telemetry_enabled) { true }

  let(:send_telemetry) { described_class.new }

  before do
    stub_const('GDK::Config::FILE', temp_path.join('gdk.yml'))
    stub_persisted_gdk_yaml({ 'telemetry' => { 'enabled' => telemetry_enabled } })
    stub_env('GL_WORKSPACE_DOMAIN_TEMPLATE', 'workspace.example.com')

    allow(GDK::Telemetry).to receive(:send_telemetry)
    allow(GDK::Telemetry).to receive(:flush_events)
    allow(FileUtils).to receive(:touch)
    allow(File).to receive(:exist?).and_call_original
  end

  describe '#run', :hide_output do
    context 'when setup flag file does not exist after 15 minutes' do
      before do
        allow(File).to receive(:exist?).with(SendTelemetry::GDK_SETUP_FLAG_FILE).and_return(false)
        allow(File).to receive(:exist?).with(SendTelemetry::GDK_TELEMETRY_FLAG_FILE).and_return(false)
        allow(send_telemetry).to receive(:wait_for_setup_flag_file).and_return(false)
        allow(send_telemetry).to receive(:sleep)
      end

      it 'sends telemetry with failure status' do
        send_telemetry.run

        expect(GDK::Telemetry).to have_received(:send_telemetry).with(false, 'setup-workspace', duration: nil)
        expect(GDK::Telemetry).to have_received(:flush_events)
      end

      it 'creates the telemetry flag file' do
        send_telemetry.run

        expect(FileUtils).to have_received(:touch).with(SendTelemetry::GDK_TELEMETRY_FLAG_FILE)
      end
    end

    context 'when setup flag file exists' do
      before do
        allow(File).to receive(:exist?).with(SendTelemetry::GDK_SETUP_FLAG_FILE).and_return(true)
        allow(File).to receive(:exist?).with(SendTelemetry::GDK_TELEMETRY_FLAG_FILE).and_return(false)
      end

      context 'when setup flag file is empty' do
        before do
          allow(File).to receive(:read).with(SendTelemetry::GDK_SETUP_FLAG_FILE).and_return('')
        end

        it 'sends telemetry with failure and nil duration' do
          send_telemetry.run

          expect(GDK::Telemetry).to have_received(:send_telemetry).with(false, 'setup-workspace', duration: nil)
          expect(GDK::Telemetry).to have_received(:flush_events)
        end
      end

      context 'when setup flag file contains duration' do
        before do
          allow(File).to receive(:read).with(SendTelemetry::GDK_SETUP_FLAG_FILE).and_return(duration.to_s)
        end

        context 'when telemetry is enabled' do
          it 'sends telemetry with success and duration' do
            send_telemetry.run

            expect(GDK::Telemetry).to have_received(:send_telemetry).with(true, 'setup-workspace', duration: duration)
            expect(GDK::Telemetry).to have_received(:flush_events)
          end

          it 'creates the telemetry flag file' do
            send_telemetry.run

            expect(FileUtils).to have_received(:touch).with(SendTelemetry::GDK_TELEMETRY_FLAG_FILE)
          end
        end

        context 'when telemetry is disabled' do
          let(:telemetry_enabled) { false }

          it 'does not send telemetry' do
            send_telemetry.run

            expect(GDK::Telemetry).not_to have_received(:send_telemetry)
            expect(GDK::Telemetry).not_to have_received(:flush_events)
          end

          it 'still creates the telemetry flag file' do
            send_telemetry.run

            expect(FileUtils).to have_received(:touch).with(SendTelemetry::GDK_TELEMETRY_FLAG_FILE)
          end
        end
      end
    end

    context 'when telemetry flag file exists' do
      before do
        allow(File).to receive(:exist?).with(SendTelemetry::GDK_SETUP_FLAG_FILE).and_return(true)
        allow(File).to receive(:exist?).with(SendTelemetry::GDK_TELEMETRY_FLAG_FILE).and_return(true)
        allow(File).to receive(:read).with(SendTelemetry::GDK_SETUP_FLAG_FILE).and_return(duration.to_s)
      end

      context 'when telemetry has already been sent' do
        let(:setup_mtime) { Time.now - 3600 } # 1 hour ago
        let(:telemetry_mtime) { Time.now - 1800 } # 30 minutes ago

        before do
          allow(File).to receive(:mtime).with(SendTelemetry::GDK_SETUP_FLAG_FILE).and_return(setup_mtime)
          allow(File).to receive(:mtime).with(SendTelemetry::GDK_TELEMETRY_FLAG_FILE).and_return(telemetry_mtime)
        end

        it 'does not send telemetry again' do
          send_telemetry.run

          expect(GDK::Telemetry).not_to have_received(:send_telemetry)
          expect(GDK::Telemetry).not_to have_received(:flush_events)
          expect(FileUtils).not_to have_received(:touch)
        end
      end

      context 'when telemetry flag file is older than setup flag file' do
        let(:setup_mtime) { Time.now - 1800 } # 30 minutes ago
        let(:telemetry_mtime) { Time.now - 3600 } # 1 hour ago

        before do
          allow(File).to receive(:mtime).with(SendTelemetry::GDK_SETUP_FLAG_FILE).and_return(setup_mtime)
          allow(File).to receive(:mtime).with(SendTelemetry::GDK_TELEMETRY_FLAG_FILE).and_return(telemetry_mtime)
        end

        it 'sends telemetry and updates the flag file' do
          send_telemetry.run

          expect(GDK::Telemetry).to have_received(:send_telemetry).with(true, 'setup-workspace', duration: duration)
          expect(GDK::Telemetry).to have_received(:flush_events)
          expect(FileUtils).to have_received(:touch).with(SendTelemetry::GDK_TELEMETRY_FLAG_FILE)
        end
      end
    end
  end
end
