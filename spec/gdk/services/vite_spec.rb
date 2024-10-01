# frozen_string_literal: true

RSpec.describe GDK::Services::Vite do
  describe '#name' do
    it { expect(subject.name).to eq 'vite' }
  end

  describe '#command' do
    it 'returns command based on config' do
      expect(subject.command).to match(%w[support/exec-cd gitlab bundle exec vite dev])
    end
  end

  describe '#enabled?' do
    it 'returns true if set `enabled: true` in the config file' do
      config = {
        'vite' => {
          'enabled' => true
        },
        'webpack' => {
          'enabled' => false
        }
      }

      stub_gdk_yaml(config)

      expect(subject.enabled?).to be(true)
    end

    it 'returns false if set `enabled: false` in the config file' do
      config = {
        'vault' => {
          'enabled' => false
        }
      }

      stub_gdk_yaml(config)

      expect(subject.enabled?).to be(false)
    end
  end
end
