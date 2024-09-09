# frozen_string_literal: true

require_relative '../../../lib/gdk/package_config'

RSpec.describe GDK::PackageHelper do
  let(:package) { :test_package }
  let(:package_config) do
    {
      package_name: 'test_package',
      package_version: '1.0.0',
      project_path: '/path/to/project',
      upload_path: '/path/to/upload',
      download_path: '/path/to/download'
    }
  end

  let(:package_helper) { described_class.new(package: package, project_id: '123', token: 'test_token') }

  before do
    stub_const('GDK::PackageConfig::PROJECTS', { test_package: package_config })
  end

  describe '#initialize' do
    it 'sets instance variables correctly' do
      expect(package_helper.package_name).to eq('test_package')
      expect(package_helper.package_path).to eq('test_package.tar.gz')
      expect(package_helper.package_version).to eq('1.0.0')
      expect(package_helper.project_path).to eq(Pathname.new('/path/to/project'))
      expect(package_helper.upload_path).to eq(Pathname.new('/path/to/upload'))
      expect(package_helper.download_path).to eq(Pathname.new('/path/to/download'))
      expect(package_helper.project_id).to eq('123')
      expect(package_helper.token).to eq('test_token')
    end
  end

  describe '#create_package' do
    let(:directory) { instance_double(Pathname, directory?: true, to_s: 'test_directory', stat: instance_double(File::Stat, mode: 0o755)) }
    let(:first_file) { instance_double(Pathname, directory?: false) }
    let(:second_file) { instance_double(Pathname, directory?: false) }
    let(:tar_double) { instance_double(Gem::Package::TarWriter) }

    it 'creates a package' do
      allow(File).to receive(:open).with('test_package.tar.gz', 'wb').and_yield(instance_double(File))
      allow(Zlib::GzipWriter).to receive(:wrap).and_yield(instance_double(Zlib::GzipWriter))
      allow(Gem::Package::TarWriter).to receive(:new).and_yield(tar_double)
      allow(package_helper.upload_path).to receive(:find).and_yield(directory).and_yield(first_file).and_yield(second_file)

      expect(tar_double).to receive(:mkdir).with('test_directory', any_args)
      expect(package_helper).to receive(:add_file_to_tar).twice
      expect(GDK::Output).to receive(:success).with(include('Package created at'))

      package_helper.create_package
    end

    it 'raises an error when an unexpected error occurs' do
      allow(File).to receive(:open).with('test_package.tar.gz', 'wb').and_raise(StandardError, 'Error message')

      expect { package_helper.create_package }.to raise_error(StandardError, /Package creation failed: Error message/)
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
      allow(File).to receive(:read).and_call_original
      allow(File).to receive(:read).with('test_package.tar.gz').and_return('package content')
      allow(http).to receive(:request).and_return(response)
      allow(Net::HTTP).to receive(:start).and_yield(http).and_return(response)
      allow(package_helper).to receive(:create_package)
    end

    it 'uploads the package successfully' do
      expect(package_helper).to receive(:create_package)
      expect(request).to receive(:[]=).with('JOB-TOKEN', 'test_token')
      expect(request).to receive(:body=).with('package content')
      expect(response).to receive(:is_a?).with(Net::HTTPSuccess).and_return(true)
      expect(GDK::Output).to receive(:success).with(include('Package uploaded successfully'))

      package_helper.upload_package
    end

    it 'raises an error when create_package fails' do
      allow(package_helper).to receive(:create_package).and_raise(StandardError, /Package creation failed: Error message/)

      expect { package_helper.upload_package }.to raise_error(StandardError, /Package creation failed: Error message/)
    end

    it 'raises an error when upload fails' do
      allow(response).to receive(:is_a?).with(Net::HTTPSuccess).and_return(false)
      allow(response).to receive(:body).and_return('Error message')

      expect(package_helper).to receive(:create_package)
      expect { package_helper.upload_package }.to raise_error(RuntimeError, /Upload failed: Error message/)
    end
  end

  describe '#download_package' do
    let(:uri) { URI.parse('https://gitlab.com/api/v4/projects/123/packages/generic/test_package/1.0.0/test_package.tar.gz') }
    let(:response) { instance_double(Net::HTTPSuccess) }
    let(:current_sha) { 'abc123' }
    let(:stored_sha) { 'def456' }

    before do
      allow(package_helper).to receive_messages(current_commit_sha: current_sha, stored_commit_sha: stored_sha)
      allow(Net::HTTP).to receive(:get_response).with(uri).and_return(response)
      allow(response).to receive(:is_a?).with(Net::HTTPSuccess).and_return(true)
      allow(response).to receive(:body).and_return('package content')
      allow(File).to receive(:write).with('test_package.tar.gz', 'package content')
    end

    context 'when current commit SHA is different from stored SHA' do
      it 'downloads the package successfully' do
        expect(package_helper).to receive(:extract_package)
        expect(File).to receive(:write).with(GDK.config.gdk_root.join('.cache', '.test_package_commit_sha'), current_sha)
        expect(GDK::Output).to receive(:info).with(include('Downloading package from'))
        expect(GDK::Output).to receive(:success).with(include('Package downloaded successfully'))

        package_helper.download_package
      end

      context 'when current commit SHA is different from stored SHA' do
        it 'downloads the package successfully' do
          expect(package_helper).to receive(:extract_package)
          expect(File).to receive(:write).with(GDK.config.gdk_root.join('.cache', '.test_package_commit_sha'), current_sha)
          expect(GDK::Output).to receive(:info).with(include('Downloading package from'))
          expect(GDK::Output).to receive(:success).with(include('Package downloaded successfully'))

          package_helper.download_package
        end

        it 'raises an error when download fails' do
          allow(response).to receive(:is_a?).with(Net::HTTPSuccess).and_return(false)
          allow(response).to receive(:body).and_return('Error message')

          expect(GDK::Output).to receive(:info).with(include('Downloading package from'))
          expect { package_helper.download_package }.to raise_error(RuntimeError, /Download failed: Error message/)
        end

        it 'raises an error when extract_package fails', :hide_output do
          allow(package_helper).to receive(:extract_package).and_raise(StandardError, 'Error message')

          expect { package_helper.download_package }.to raise_error(StandardError, /Error message/)
        end
      end

      context 'when current commit SHA matches stored SHA' do
        let(:current_sha) { stored_sha }

        it 'does not download the package' do
          expect(package_helper).not_to receive(:extract_package)
          expect(File).not_to receive(:write)
          expect(GDK::Output).to receive(:success).with(include('No changes detected'))
          expect(Net::HTTP).not_to receive(:get_response).with(uri)

          package_helper.download_package
        end
      end
    end

    context 'when OS and architecture are not supported' do
      before do
        allow(GDK::Machine).to receive_messages(platform: 'unsupported_os', architecture: 'unsupported_arch')
      end

      it 'does not download the package' do
        expect(GDK::Output).to receive(:info).with(include('Unsupported OS or architecture detected'))
        expect(Net::HTTP).not_to receive(:get_response).with(uri)

        package_helper.download_package
      end
    end
  end

  describe '#extract_package' do
    it 'raises an error when no matching files are found' do
      allow(package_helper).to receive(:os_arch_name).and_return('unsupported-os-arch')

      allow(package_helper.download_path).to receive(:mkpath)
      allow(File).to receive(:open).with('test_package.tar.gz', 'rb').and_yield(instance_double(File))
      allow(Zlib::GzipReader).to receive(:wrap).and_yield(instance_double(Zlib::GzipReader))
      stub_tar_reader

      expect { package_helper.extract_package }.to raise_error(RuntimeError, /Extraction failed: No matching entries found in #{package_helper.package_path}/)
    end
  end

  def stub_tar_reader
    tar_reader = instance_double(Gem::Package::TarReader)
    allow(Gem::Package::TarReader).to receive(:new).and_yield(tar_reader)
    allow(tar_reader).to receive(:each).and_yield(instance_double(Gem::Package::TarReader::Entry, full_name: 'fake/path/to/file'))
  end
end
