# frozen_string_literal: true

require 'spec_helper'

RSpec.describe GDK::Diagnostic::Uptime do
  include ShelloutHelper

  subject(:diagnostic) { described_class.new }

  before do
    shellout_double = gdk_shellout_double(run: uptime_output)
    allow_gdk_shellout_command('uptime').and_return(shellout_double)
  end

  context 'when uptime is less than 24 hours' do
    let(:uptime_output) { '14:44 up 5:19, 2 users, load averages: 2.33 2.40 2.49' }

    describe '#success?' do
      it { expect(diagnostic.success?).to be(true) }
    end

    describe '#detail' do
      it { expect(diagnostic.detail).to be_nil }
    end
  end

  context 'when uptime is more than 24 hours' do
    let(:uptime_output) { '14:44 up 26:05, 2 users, load averages: 2.33 2.40 2.49' }

    describe '#success?' do
      it 'returns false' do
        expect(diagnostic.success?).to be(false)
      end
    end

    describe '#detail' do
      it 'returns a warning message' do
        expect(diagnostic.detail).to eq <<~MESSAGE
          Your machine has been up for 26 hours.

          We highly recommended that you reboot your machine if you are encountering
          issues with GDK and it has been up for more than 24 hours.
        MESSAGE
      end
    end
  end

  context 'when uptime command returns unexpected output' do
    let(:uptime_output) { '14:44, load averages: 2.33 2.40 2.49' }

    describe '#success?' do
      it 'returns true' do
        expect(diagnostic.success?).to be(true)
      end
    end

    describe '#detail' do
      it 'returns nil' do
        expect(diagnostic.detail).to be_nil
      end
    end
  end
end
