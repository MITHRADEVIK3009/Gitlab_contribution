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

    it 'raises UserInteractionRequired when arguments are missing' do
      expect { command.run([]) }.to raise_error(GDK::UserInteractionRequired, 'Usage: gdk send-telemetry <metric> <value>')
    end

    it 'raises UserInteractionRequired when only metric is given' do
      expect { command.run([metric]) }.to raise_error(GDK::UserInteractionRequired, 'Usage: gdk send-telemetry <metric> <value>')
    end
  end
end
