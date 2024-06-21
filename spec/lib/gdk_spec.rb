# frozen_string_literal: true

RSpec.describe GDK do
  describe '.config' do
    it 'returns memoized config' do
      stub_gdk_yaml({})

      config = described_class.config
      expect(described_class.config).to eql(config)
    end
  end

  describe '.main' do
    it 'delegates ARGV to Command.run' do
      args = ['args']
      stub_const('ARGV', args)

      expect(GDK::Command).to receive(:run).with(args)

      described_class.main
    end
  end
end
