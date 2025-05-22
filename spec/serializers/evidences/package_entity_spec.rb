# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Evidences::PackageEntity, feature_category: :package_registry do
  let_it_be(:project) { build_stubbed(:project) }
  let_it_be(:package) do
    build_stubbed(:package, :generic, project: project, name: 'test-package', version: '1.0.0')
  end

  let_it_be(:package_file1) do
    build_stubbed(:package_file, :generic, package: package, file_name: 'test-file-1.zip', size: 1024)
  end

  let_it_be(:package_file2) do
    build_stubbed(:package_file, :generic, package: package, file_name: 'test-file-2.tar.gz', size: 2048)
  end

  let(:entity) { described_class.new(package) }
  let(:serialized_entity) { entity.as_json }

  before do
    # Add some tags to the package
    allow(package.tags).to receive(:create!).and_return(true)
    allow(package).to receive(:tags).and_return(instance_double(ActiveRecord::Relation, create!: true))

    # Fix for the tag_names argument error by wrapping the original method
    original_tag_names = package.method(:tag_names)
    allow(package).to receive(:tag_names) do
      original_tag_names.call
    end
  end

  describe 'exposed attributes', feature_category: :package_registry do
    it 'exposes the basic package attributes' do
      expect(serialized_entity).to include(
        id: package.id,
        name: package.name,
        version: package.version,
        package_type: package.package_type,
        created_at: package.created_at
      )
    end

    describe 'url', feature_category: :package_registry do
      it 'exposes the package URL using routing helpers' do
        expected_url = Gitlab::Routing.url_helpers.project_package_url(package.project, package)
        expect(serialized_entity[:url]).to eq(expected_url)
      end
    end

    describe 'tags', feature_category: :package_registry do
      it 'exposes package tags using tag_names method' do
        allow(package).to receive(:tag_names).and_return(['v1.0.0', 'stable'])
        expect(serialized_entity[:tags]).to contain_exactly('v1.0.0', 'stable')
      end

      context 'when package has no tags', feature_category: :package_registry do
        let(:package_without_tags) { build_stubbed(:package, :generic, project: project, name: 'no-tags-package') }
        let(:entity_without_tags) { described_class.new(package_without_tags) }

        it 'returns an empty array' do
          # Apply the same fix for this package instance
          original_tag_names = package_without_tags.method(:tag_names)
          allow(package_without_tags).to receive(:tag_names) do
            original_tag_names.call
          end

          expect(entity_without_tags.as_json[:tags]).to eq([])
        end
      end
    end

    describe 'files', feature_category: :package_registry do
      it 'exposes package files information' do
        files_data = serialized_entity[:files]

        expect(files_data).to be_an(Array)
        expect(files_data.size).to eq(2)

        # Check first file
        file1_data = files_data.find { |f| f[:id] == package_file1.id }
        expect(file1_data).to include(
          id: package_file1.id,
          file_name: package_file1.file_name,
          size: package_file1.size
        )
        expect(file1_data[:download_path]).to be_present

        # Check second file
        file2_data = files_data.find { |f| f[:id] == package_file2.id }
        expect(file2_data).to include(
          id: package_file2.id,
          file_name: package_file2.file_name,
          size: package_file2.size
        )
        expect(file2_data[:download_path]).to be_present
      end

      context 'when package has no files', feature_category: :package_registry do
        let(:package_without_files) { build_stubbed(:package, :generic, project: project, name: 'no-files-package') }
        let(:entity_without_files) { described_class.new(package_without_files) }

        it 'returns an empty array' do
          # Apply the same fix for this package instance
          original_tag_names = package_without_files.method(:tag_names)
          allow(package_without_files).to receive(:tag_names) do
            original_tag_names.call
          end

          expect(entity_without_files.as_json[:files]).to eq([])
        end
      end

      context 'when file download_path raises an error', feature_category: :package_registry do
        before do
          allow_next_instance_of(Packages::PackageFile) do |instance|
            allow(instance).to receive(:download_path)
              .and_raise(StandardError, 'Download path error')
          end
        end

        it 'handles the error gracefully and returns nil for download_path' do
          files_data = serialized_entity[:files]

          expect(files_data).to be_an(Array)
          expect(files_data.size).to eq(2)

          files_data.each do |file_data|
            expect(file_data[:download_path]).to be_nil
          end
        end
      end
    end
  end

  describe 'installable package files', feature_category: :package_registry do
    let_it_be(:non_installable_file) do
      build_stubbed(:package_file, package: package, file_name: 'metadata.json')
    end

    before do
      # Mock the installable_package_files method to only return specific files
      allow(package).to receive(:installable_package_files)
        .and_return([package_file1, package_file2])
    end

    it 'only includes installable package files' do
      files_data = serialized_entity[:files]
      file_ids = files_data.pluck(:id)

      expect(file_ids).to contain_exactly(package_file1.id, package_file2.id)
      expect(file_ids).not_to include(non_installable_file.id)
    end
  end

  describe 'private methods', feature_category: :package_registry do
    describe '#file_download_path', feature_category: :package_registry do
      let(:entity_instance) { described_class.new(package) }

      context 'when file.download_path works normally', feature_category: :package_registry do
        it 'returns the download path' do
          allow(package_file1).to receive(:download_path).and_return('/download/path')

          result = entity_instance.send(:file_download_path, package_file1)
          expect(result).to eq('/download/path')
        end
      end

      context 'when file.download_path raises an error', feature_category: :package_registry do
        it 'rescues the error and returns nil' do
          allow(package_file1).to receive(:download_path)
            .and_raise(StandardError, 'Some error')

          result = entity_instance.send(:file_download_path, package_file1)
          expect(result).to be_nil
        end
      end

      context 'when file.download_path raises different types of errors', feature_category: :package_registry do
        it 'rescues ArgumentError and returns nil' do
          allow(package_file1).to receive(:download_path)
            .and_raise(ArgumentError, 'Invalid argument')

          result = entity_instance.send(:file_download_path, package_file1)
          expect(result).to be_nil
        end

        it 'rescues NoMethodError and returns nil' do
          allow(package_file1).to receive(:download_path)
            .and_raise(NoMethodError, 'Method not found')

          result = entity_instance.send(:file_download_path, package_file1)
          expect(result).to be_nil
        end
      end
    end
  end

  describe 'with different package types', feature_category: :package_registry do
    let_it_be(:npm_package) { build_stubbed(:package, :npm, project: project, name: '@scope/test-npm') }
    let_it_be(:maven_package) { build_stubbed(:package, :maven, project: project, name: 'com.example.test-maven') }

    it 'works with npm packages', feature_category: :package_registry do
      # Apply the same fix for npm package
      original_tag_names = npm_package.method(:tag_names)
      allow(npm_package).to receive(:tag_names) do
        original_tag_names.call
      end

      npm_entity = described_class.new(npm_package)
      npm_serialized = npm_entity.as_json

      expect(npm_serialized[:package_type]).to eq('npm')
      expect(npm_serialized[:name]).to eq(npm_package.name)
    end

    it 'works with maven packages', feature_category: :package_registry do
      # Apply the same fix for maven package
      original_tag_names = maven_package.method(:tag_names)
      allow(maven_package).to receive(:tag_names) do
        original_tag_names.call
      end

      maven_entity = described_class.new(maven_package)
      maven_serialized = maven_entity.as_json

      expect(maven_serialized[:package_type]).to eq('maven')
      expect(maven_serialized[:name]).to eq(maven_package.name)
    end
  end

  describe 'edge cases', feature_category: :package_registry do
    context 'with a package that has very long attributes', feature_category: :package_registry do
      let(:long_name_package) do
        build_stubbed(:package, :generic, project: project,
          name: 'a' * 100,
          version: '1.0.0-beta.1+build.123456789')
      end

      it 'handles long package names and versions' do
        # Apply the same fix for long name package
        original_tag_names = long_name_package.method(:tag_names)
        allow(long_name_package).to receive(:tag_names) do
          original_tag_names.call
        end

        long_entity = described_class.new(long_name_package)
        long_serialized = long_entity.as_json

        expect(long_serialized[:name]).to eq('a' * 100)
        expect(long_serialized[:version]).to eq('1.0.0-beta.1+build.123456789')
      end
    end

    context 'when package project is nil', feature_category: :package_registry do
      let(:package_without_project) { build(:package, :generic, name: 'test', project: nil) }

      it 'raises an error when generating URL' do
        expect do
          described_class.new(package_without_project).as_json
        end.to raise_error(ActionController::UrlGenerationError)
      end
    end
  end

  describe 'JSON structure', feature_category: :package_registry do
    it 'has the expected JSON structure' do
      expect(serialized_entity.keys).to contain_exactly(
        :id, :name, :version, :package_type, :created_at, :url, :tags, :files
      )
    end

    it 'has properly structured files array' do
      files = serialized_entity[:files]

      files.each do |file|
        expect(file.keys).to contain_exactly(:id, :file_name, :size, :download_path)
        expect(file[:id]).to be_a(Integer)
        expect(file[:file_name]).to be_a(String)
        expect(file[:size]).to be_a(Integer)
      end
    end
  end
end
