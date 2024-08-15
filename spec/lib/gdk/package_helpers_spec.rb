# frozen_string_literal: true

RSpec.describe GDK::PackageHelpers do
  let(:package_helpers) do
    described_class.new(
      bin_path: '/path/to/bin',
      package_path: '/path/to/package.tar.gz',
      package_name: 'test_package',
      package_version: '1.0.0',
      project_id: '123',
      project_path: '/path/to/project',
      token: 'test_token'
    )
  end

  before do
    stub_env('BIN_PATH', nil)
    stub_env('PACKAGE_PATH', nil)
    stub_env('PACKAGE_NAME', nil)
    stub_env('PACKAGE_VERSION', nil)
    stub_env('PROJECT_PATH', nil)
  end

  describe '#initialize' do
    it 'sets instance variables correctly' do
      expect(package_helpers.bin_path).to eq('/path/to/bin')
      expect(package_helpers.package_path).to eq('/path/to/package.tar.gz')
      expect(package_helpers.package_name).to eq('test_package')
      expect(package_helpers.package_version).to eq('1.0.0')
      expect(package_helpers.project_path).to eq('/path/to/project')
      expect(package_helpers.project_id).to eq('123')
      expect(package_helpers.token).to eq('test_token')
    end
  end

  describe '#create_package' do
    it 'creates a package file' do
      allow(File).to receive(:open).with('/path/to/package.tar.gz', 'wb').and_yield(instance_double(File))
      allow(Zlib::GzipWriter).to receive(:wrap).and_yield(instance_double(Zlib::GzipWriter))
      allow(Gem::Package::TarWriter).to receive(:new).and_yield(instance_double(Gem::Package::TarWriter))
      allow(Dir).to receive(:glob).with('/path/to/bin/**/*').and_return(%w[file1 file2])

      expect(package_helpers).to receive(:add_file_to_tar).twice
      expect(GDK::Output).to receive(:success).with(include('Package created at'))

      package_helpers.create_package
    end

    it 'raises an error when an unexpected error occurs' do
      allow(File).to receive(:open).with('/path/to/package.tar.gz', 'wb').and_raise(StandardError, 'Error message')

      expect { package_helpers.create_package }.to raise_error(StandardError, /Package creation failed: Error message/)
    end
  end

  describe '#upload_package' do
    let(:uri) { URI.parse('https://gitlab.com/api/v4/projects/123/packages/generic/test_package/1.0.0/package.tar.gz') }
    let(:request) { instance_double(Net::HTTP::Put) }
    let(:http) { instance_double(Net::HTTP) }
    let(:response) { instance_double(Net::HTTPSuccess, is_a?: true) }

    before do
      allow(Net::HTTP::Put).to receive(:new).and_return(request)
      allow(request).to receive(:[]=).with('JOB-TOKEN', 'test_token')
      allow(request).to receive(:body=).with('package content')
      allow(File).to receive(:read).with('/path/to/package.tar.gz').and_return('package content')
      allow(http).to receive(:request).and_return(response)
      allow(Net::HTTP).to receive(:start).and_yield(http).and_return(response)
    end

    it 'uploads the package successfully' do
      expect(request).to receive(:[]=).with('JOB-TOKEN', 'test_token')
      expect(request).to receive(:body=).with('package content')
      expect(response).to receive(:is_a?).with(Net::HTTPSuccess).and_return(true)

      expect(GDK::Output).to receive(:success).with(include('Package uploaded successfully'))

      package_helpers.upload_package
    end

    it 'raises an error if upload fails' do
      allow(response).to receive(:is_a?).with(Net::HTTPSuccess).and_return(false)
      allow(response).to receive(:body).and_return('Error message')

      expect { package_helpers.upload_package }.to raise_error(RuntimeError, /Upload failed: Error message/)
    end
  end

  describe '#download_package' do
    let(:uri) { URI.parse('https://gitlab.com/api/v4/projects/123/packages/generic/test_package/1.0.0/package.tar.gz') }
    let(:response) { instance_double(Net::HTTPSuccess) }
    let(:current_sha) { 'abc123' }
    let(:stored_sha) { 'def456' }

    before do
      allow(package_helpers).to receive_messages(current_commit_sha: current_sha, stored_commit_sha: stored_sha)
      allow(Net::HTTP).to receive(:get_response).with(uri).and_return(response)
    end

    context 'when current commit SHA is different from stored SHA' do
      it 'downloads the package successfully' do
        allow(response).to receive(:is_a?).with(Net::HTTPSuccess).and_return(true)
        allow(response).to receive(:body).and_return('package content')
        allow(File).to receive(:write).with('/path/to/package.tar.gz', 'package content')

        expect(package_helpers).to receive(:store_commit_sha).with(current_sha)
        expect(GDK::Output).to receive(:info).with(include('Downloading package from'))
        expect(GDK::Output).to receive(:success).with(include('Package downloaded successfully'))

        package_helpers.download_package
      end

      it 'raises an error if download fails' do
        allow(response).to receive(:is_a?).with(Net::HTTPSuccess).and_return(false)
        allow(response).to receive(:body).and_return('Error message')

        expect { package_helpers.download_package }.to raise_error(RuntimeError, /Download failed: Error message/)
      end
    end

    context 'when current commit SHA matches stored SHA' do
      let(:current_sha) { stored_sha }

      it 'does not download the package' do
        expect(package_helpers).not_to receive(:store_commit_sha)
        expect(GDK::Output).to receive(:success).with(include('No changes detected'))

        package_helpers.download_package
      end
    end
  end
end
