# frozen_string_literal: true

require 'spec_helper'

RSpec.describe ReleaseHighlights::Validator, feature_category: :activation do
  let(:fixtures_path) { 'spec/fixtures/whats_new' }
  let(:yaml_path) { File.join(fixtures_path, 'valid.yml') }
  let(:invalid_yaml_path) { File.join(fixtures_path, 'invalid.yml') }

  shared_context 'with file paths' do |paths|
    before do
      allow(ReleaseHighlight).to receive(:file_paths).and_return(paths)
    end
  end

  describe '#valid?' do
    subject { validator.valid? }

    let(:validator) { described_class.new(file: yaml_path) }

    context 'with a valid file' do
      it 'passes entries to entry validator and returns true' do
        expect(ReleaseHighlights::Validator::Entry).to receive(:new).exactly(:twice).and_call_original
        expect(subject).to be true
        expect(validator.errors).to be_empty
      end
    end

    context 'with an invalid file' do
      let(:yaml_path) { invalid_yaml_path }

      it 'returns false and has errors' do
        expect(subject).to be false
        expect(validator.errors).not_to be_empty
      end
    end
  end

  describe '.validate_all!' do
    subject { described_class.validate_all! }

    context 'with valid files' do
      include_context 'with file paths', -> { [yaml_path, yaml_path] }.call

      it { is_expected.to be true }
    end

    context 'with an invalid file' do
      include_context 'with file paths', -> { [invalid_yaml_path, yaml_path] }.call

      it { is_expected.to be false }
    end
  end

  describe '.error_message' do
    subject do
      described_class.validate_all!
      described_class.error_message
    end

    context 'with a valid file' do
      include_context 'with file paths', -> { [yaml_path] }.call

      it { is_expected.to be_empty }
    end

    context 'with an invalid file' do
      include_context 'with file paths', -> { [invalid_yaml_path] }.call

      it 'returns a nice error message' do
        expect(subject).to include("Validation failed for #{invalid_yaml_path}")
        expect(subject).to include('Available in must be one of ["Free", "Premium", "Ultimate"]')
      end
    end
  end

  describe 'when validating all files' do
    include_context 'with file paths', -> { [yaml_path] }.call

    it 'they should have no errors', :permit_dns, :slow do
      described_class.instance_variable_set(:@parsed_files_cache, {})

      expect(described_class.validate_all!).to be_truthy, described_class.error_message
    end
  end
end
