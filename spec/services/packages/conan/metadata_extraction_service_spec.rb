# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Packages::Conan::MetadataExtractionService, feature_category: :package_registry do
  describe '#execute' do
    let_it_be(:package_reference) { create(:conan_package_reference, info: {}) }
    let_it_be(:package_file) do
      create(:conan_package_file, :conan_package_info, conan_package_reference: package_reference)
    end

    subject(:service) { described_class.new(package_file).execute }

    describe 'parsing conaninfo files' do
      using RSpec::Parameterized::TableSyntax

      where(:conaninfo_fixture, :expected_json) do
        'conaninfo.txt'         | 'conaninfo.json'
        'conaninfo_minimal.txt' | 'conaninfo_minimal.json'
      end

      with_them do
        let(:package_file) do
          create(:conan_package_file, :conan_package_info,
            conaninfo_fixture: conaninfo_fixture,
            conan_package_reference: package_reference)
        end

        it 'updates the package reference info', :aggregate_failures do
          expected_metadata = Gitlab::Json.parse(
            File.read(Rails.root.join("spec/fixtures/packages/conan/parsed_conaninfo/#{expected_json}"))
          )

          expect { service }
            .to change { package_file.conan_file_metadatum.package_reference.reload.info }
            .from({})
            .to(eq(expected_metadata))
        end
      end
    end

    context 'with file too large' do
      before do
        allow(package_file).to receive(:size).and_return(::Packages::Conan::PackageReference::MAX_INFO_SIZE + 1)
      end

      it 'raises ExtractionError and does not update package reference info' do
        expect { service }
          .to raise_error(described_class::ExtractionError, 'conaninfo.txt file too large')
          .and not_change { package_file.conan_file_metadatum.package_reference.reload.info }
      end
    end

    context 'with invalid conaninfo.txt' do
      let(:package_file) do
        create(:conan_package_file, :conan_package_info, conaninfo_fixture: 'conaninfo_invalid.txt',
          conan_package_reference: package_reference)
      end

      before do
        package_reference.info = {}
        package_reference.save!
      end

      it 'raises ExtractionError and does not update package reference info' do
        expect { service }
          .to raise_error(described_class::ExtractionError,
            'Error while parsing conaninfo.txt: Invalid section header: [missing_bracket')
          .and not_change { package_file.conan_file_metadatum.package_reference.reload.info }
      end
    end
  end
end
