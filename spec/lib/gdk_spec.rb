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

  describe '.set_pkg_config_path' do
    before do
      stub_const('RUBY_PLATFORM', platform)
      stub_env('PKG_CONFIG_PATH', nil)
    end

    context 'on non-darwin platforms' do
      let(:platform) { 'x86_64-linux' }

      it 'does not set PKG_CONFIG_PATH' do
        described_class.set_pkg_config_path

        expect(ENV.fetch('PKG_CONFIG_PATH', nil)).to be_nil
      end
    end

    context 'on darwin platforms' do
      let(:platform) { 'arm64-darwin' }

      context 'when homebrew is in /opt/homebrew' do
        before do
          allow(File).to receive(:executable?).with('/opt/homebrew/bin/brew').and_return(true)
          allow(File).to receive(:executable?).with('/usr/local/bin/brew').and_return(false)
        end

        it 'sets PKG_CONFIG_PATH with /opt/homebrew prefix' do
          described_class.set_pkg_config_path

          expected_path = '/opt/homebrew/opt/openssl/lib/pkgconfig:/opt/homebrew/opt/icu4c/lib/pkgconfig'
          expect(ENV.fetch('PKG_CONFIG_PATH', nil)).to eq(expected_path)
        end
      end

      context 'when homebrew is in /usr/local' do
        before do
          allow(File).to receive(:executable?).with('/opt/homebrew/bin/brew').and_return(false)
          allow(File).to receive(:executable?).with('/usr/local/bin/brew').and_return(true)
        end

        it 'sets PKG_CONFIG_PATH with /usr/local prefix' do
          described_class.set_pkg_config_path

          expected_path = '/usr/local/opt/openssl/lib/pkgconfig:/usr/local/opt/icu4c/lib/pkgconfig'
          expect(ENV.fetch('PKG_CONFIG_PATH', nil)).to eq(expected_path)
        end
      end

      context 'when homebrew is not found' do
        before do
          allow(File).to receive(:executable?).with('/opt/homebrew/bin/brew').and_return(false)
          allow(File).to receive(:executable?).with('/usr/local/bin/brew').and_return(false)
          allow(GDK::Output).to receive(:error)

          allow(described_class).to receive(:exit)
        end

        it 'outputs an error and exits' do
          described_class.set_pkg_config_path

          expect(GDK::Output).to have_received(:error).with('ERROR: Homebrew is required but cannot be found.')
          expect(described_class).to have_received(:exit).with(-1)
        end
      end
    end
  end
end
