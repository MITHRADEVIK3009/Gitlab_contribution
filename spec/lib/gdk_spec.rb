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
    it 'calls setup_rake and delegates ARGV to Command.run' do
      expect(described_class).to receive(:setup_rake)

      args = ['args']
      stub_const('ARGV', args)

      expect(GDK::Command).to receive(:run).with(args)

      described_class.main
    end
  end

  describe '.pwd' do
    it 'returns the current working directory' do
      expect(Dir).to receive(:pwd).and_return('/foo')

      expect(described_class.pwd).to eq('/foo')
    end

    context 'while executing GDK.main' do
      it 'returns the user\'s working directory' do
        allow(described_class).to receive(:setup_rake)
        allow(Dir).to receive(:chdir)

        args = ['args']
        stub_const('ARGV', args)
        allow(GDK::Command).to receive(:run).with(args) do
          expect(described_class.pwd).to eq(Dir.pwd)
        end

        described_class.main
      end
    end
  end

  describe '.setup_rake' do
    it 'initializes rake' do
      expect(Rake.application).to receive(:init)
        .with('rake', %W[--rakefile #{described_class.root}/Rakefile])

      expect(Rake.application).to receive(:load_rakefile)

      described_class.setup_rake
    end
  end
end
