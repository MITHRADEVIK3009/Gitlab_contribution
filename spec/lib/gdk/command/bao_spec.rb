# frozen_string_literal: true

RSpec.describe GDK::Command::Bao do
  context 'with openbao enabled' do
    before do
      stub_gdk_yaml(
        {
          'openbao' => {
            'enabled' => true
          }
        }
      )
    end

    context 'with configure argument' do
      let(:input) { %w[configure] }

      it 'calls configure' do
        expect(GDK::OpenBao).to receive_message_chain(:new, :configure)

        subject.run(input)
      end
    end

    context 'without arguments' do
      it 'does nothing' do
        expect(GDK::OpenBao).not_to receive(:new)
        expect(GDK::Output).to receive(:warn).with('Usage: gdk bao configure')

        subject.run
      end
    end
  end

  context 'with openbao disabled' do
    it 'outputs an error message' do
      expect(GDK::Output).to receive(:warn).with('OpenBao is not enabled. See doc/howto/openbao.md for getting started with OpenBao.')

      subject.run
    end
  end
end
