# frozen_string_literal: true

RSpec.describe GDK::Services::Vite do
  describe '#name' do
    it { expect(subject.name).to eq 'vite' }
  end

  describe '#command' do
    it 'returns command based on config' do
      expect(subject.command).to match(%(support/exec-cd gitlab bundle exec vite dev))
    end
  end

  describe '#enabled?' do
    it 'is false by default' do
      config = {
        'vault' => {
          'enabled' => false
        }
      }

      stub_gdk_yaml(config)

      expect(subject.enabled?).to be(false)
    end

    context 'when vite enabled' do
      let(:config) do
        {
          'vite' => {
            'enabled' => true
          }
        }
      end

      context 'and webpack is enabled as well' do
        before do
          config['webpack'] = { 'enabled' => true }
        end

        it 'raises UnsupportedConfiguration error' do
          stub_gdk_yaml(config)

          expected_error = <<~ERROR.strip
            Running vite and webpack at the same time is unsupported.
            Consider running `gdk config set webpack.enabled false` to disable webpack
          ERROR

          expect { subject.enabled? }.to raise_error(GDK::ConfigSettings::UnsupportedConfiguration, expected_error)
        end
      end

      context 'and webpack is disabled' do
        before do
          config['webpack'] = { 'enabled' => false }
        end

        it 'is true' do
          stub_gdk_yaml(config)

          expect(subject.enabled?).to be(true)
        end
      end
    end
  end
end
