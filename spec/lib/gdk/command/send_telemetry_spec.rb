# frozen_string_literal: true

require 'spec_helper'

RSpec.describe GDK::Command::SendTelemetry do
  subject(:command) { described_class.new }

  let(:metric) { 'rspec_setup_duration' }
  let(:value) { '12.3' }

  before do
    allow(GDK::Output).to receive(:puts)
    allow(GDK::Output).to receive(:debug)
    allow(GDK::Telemetry).to receive(:send_custom_event)
  end

  describe '#run' do
    it 'returns true and sends telemetry when metric and value are given' do
      result = command.run([metric, value])

      expect(GDK::Telemetry).to have_received(:send_custom_event).with(metric, value)
      expect(GDK::Output).to have_received(:debug).with("Telemetry event sent: metric=#{metric}, value=#{value}")
      expect(result).to be(true)
    end

    it 'prints usage and returns false when arguments are missing' do
      result = command.run([])

      expect(GDK::Output).to have_received(:puts).with('Usage: gdk send-telemetry <metric> <value>')
      expect(GDK::Telemetry).not_to have_received(:send_custom_event)
      expect(result).to be(false)
    end

    it 'prints usage and returns false when only metric is given' do
      result = command.run([metric])

      expect(GDK::Output).to have_received(:puts).with('Usage: gdk send-telemetry <metric> <value>')
      expect(GDK::Telemetry).not_to have_received(:send_custom_event)
      expect(result).to be(false)
    end
  end
end
