# frozen_string_literal: true

RSpec.describe GDK::Command::Install do
  include ShelloutHelper

  let(:args) { [] }

  before do
    allow(GDK).to receive(:make).with('install').and_return(sh)
  end

  context 'when install fails' do
    let(:sh) { gdk_shellout_double(success?: false, stderr_str: nil) }

    it 'returns an error message' do
      expect { subject.run(args) }.to output(/Failed to install/).to_stderr.and output(/You can try the following that may be of assistance/).to_stdout
    end

    it 'does not render announcements', :hide_output do
      expect_any_instance_of(GDK::Announcements).not_to receive(:render_all)

      subject.run(args)
    end
  end

  context 'when install succeeds' do
    let(:sh) { gdk_shellout_double(success?: true) }

    it 'finishes without problem' do
      expect { subject.run(args) }.not_to raise_error
    end

    it 'renders announcements' do
      expect_any_instance_of(GDK::Announcements).to receive(:render_all)

      subject.run(args)
    end
  end
end
