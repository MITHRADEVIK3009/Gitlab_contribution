# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Packages::Pypi::CreatePackageService, :aggregate_failures, feature_category: :package_registry do
  include PackagesManagerApiSpecHelpers
  using RSpec::Parameterized::TableSyntax

  let_it_be(:project) { create(:project) }
  let_it_be(:user) { project.owner }

  let(:sha256) { '1' * 64 }
  let(:md5) { '567' }

  let(:requires_python) { '>=2.7' }
  let(:temp_file_name) { 'foo.tgz' }
  let(:params) do
    {
      name: 'foo',
      version: '1.0',
      content: temp_file(temp_file_name),
      requires_python: requires_python,
      sha256_digest: sha256,
      md5_digest: md5
    }
  end

  subject(:execute_service) { described_class.new(project, user, params).execute }

  shared_examples 'a success service response while creating a valid pypi package' do
    it_behaves_like 'returning a success service response'

    it 'creates the package' do
      expect { execute_service }.to change { Packages::Package.pypi.count }.by(1)
                                .and change { Packages::PackageFile.count }.by(1)

      expect(created_package.name).to eq params[:name]
      expect(created_package.version).to eq params[:version]

      expect(created_package.pypi_metadatum.required_python).to eq requires_python
      expect(created_package.package_files.size).to eq 1
      expect(created_package.package_files.first.file_name).to eq temp_file_name
      expect(created_package.package_files.first.file_sha256).to eq sha256
      expect(created_package.package_files.first.file_md5).to eq md5
    end
  end

  shared_examples 'an error response while not creating a pypi package' do |message:, reason:|
    it_behaves_like 'returning an error service response', message: message
    it { is_expected.to have_attributes(reason: reason) }

    it 'does not create any pypi-related package records' do
      expect { execute_service }
        .to not_change { Packages::Package.count }
        .and not_change { Packages::Package.pypi.count }
        .and not_change { Packages::PackageFile.count }
    end
  end

  describe '#execute' do
    let(:created_package) { Packages::Package.pypi.last }

    context 'with unauthorized user' do
      let_it_be(:user) { create(:user) }

      it_behaves_like 'an error response while not creating a pypi package', message: 'Unauthorized',
        reason: :unauthorized
    end

    context 'without user' do
      let_it_be(:user) { nil }

      it_behaves_like 'an error response while not creating a pypi package', message: 'Unauthorized',
        reason: :unauthorized
    end

    context 'without an existing package' do
      it_behaves_like 'a success service response while creating a valid pypi package'

      context 'when pypi_extract_package_model is disabled' do
        before do
          stub_feature_flags(pypi_extract_pypi_package_model: false)
        end

        it 'creates the package' do
          expect { execute_service }.to change { Packages::Package.pypi.count }.by(1)
        end
      end
    end

    context 'with FIPS mode', :fips_mode do
      let(:md5) { nil }
      let(:params) { super().merge(md5_digest: '567') }

      it_behaves_like 'a success service response while creating a valid pypi package'
    end

    context 'without required_python' do
      before do
        params.delete(:requires_python)
      end

      it 'creates the package' do
        expect { execute_service }.to change { Packages::Package.pypi.count }.by(1)

        expect(created_package.pypi_metadatum.required_python).to eq ''
      end
    end

    context 'with additional metadata' do
      let(:params) do
        super().merge!(
          metadata_version: '2.3',
          author_email: 'cschultz@example.com, snoopy@peanuts.com',
          description: 'Example description',
          description_content_type: 'text/plain',
          summary: 'A module for collecting votes from beagles.',
          keywords: 'dog,puppy,voting,election'
        )
      end

      it_behaves_like 'a success service response while creating a valid pypi package'

      it 'includes additional metadata' do
        execute_service

        expect(created_package.pypi_metadatum).to have_attributes(
          metadata_version: '2.3',
          author_email: 'cschultz@example.com, snoopy@peanuts.com',
          description: 'Example description',
          description_content_type: 'text/plain',
          summary: 'A module for collecting votes from beagles.',
          keywords: 'dog,puppy,voting,election'
        )
      end
    end

    context 'with a very long metadata field' do
      where(:field_name, :param_name, :max_length) do
        :required_python          | :requires_python | ::Packages::Pypi::Metadatum::MAX_REQUIRED_PYTHON_LENGTH
        :keywords                 | nil              | ::Packages::Pypi::Metadatum::MAX_KEYWORDS_LENGTH
        :metadata_version         | nil              | ::Packages::Pypi::Metadatum::MAX_METADATA_VERSION_LENGTH
        :description              | nil              | ::Packages::Pypi::Metadatum::MAX_DESCRIPTION_LENGTH
        :summary                  | nil              | ::Packages::Pypi::Metadatum::MAX_SUMMARY_LENGTH
        :description_content_type | nil              | ::Packages::Pypi::Metadatum::MAX_DESCRIPTION_CONTENT_TYPE_LENGTH
        :author_email             | nil              | ::Packages::Pypi::Metadatum::MAX_AUTHOR_EMAIL_LENGTH
      end

      with_them do
        let(:truncated_field) { ('x' * (max_length + 1)).truncate(max_length) }

        before do
          key = param_name || field_name

          params.merge!(
            { key.to_sym => 'x' * (max_length + 1) }
          )
        end

        it_behaves_like 'a success service response while creating a valid pypi package'

        it 'truncates the field and creates the package and its metadata' do
          expect { execute_service }.to change { Packages::Package.pypi.count }.by(1)
                                    .and change { Packages::Pypi::Metadatum.count }.by(1)

          expect(created_package.pypi_metadatum.public_send(field_name)).to eq(truncated_field)
        end
      end
    end

    it_behaves_like 'assigns the package creator' do
      let(:package) { created_package }
    end

    it_behaves_like 'assigns build to package' do
      let(:subject) { super().payload.fetch(:package) }
    end

    it_behaves_like 'assigns status to package' do
      let(:subject) { super().payload.fetch(:package) }
    end

    context 'with an existing package' do
      before do
        described_class.new(project, user, params).execute
      end

      context 'with an existing file' do
        before do
          params[:content] = temp_file('foo.tgz')
          params[:sha256_digest] = sha256
          params[:md5_digest] = md5
        end

        it_behaves_like 'an error response while not creating a pypi package',
          message: 'Validation failed: File name has already been taken',
          reason: :invalid_parameter

        context 'with a pending_destruction package' do
          before do
            Packages::Package.pypi.last.pending_destruction!
          end

          it_behaves_like 'a success service response while creating a valid pypi package'
        end
      end

      context 'without an existing file' do
        before do
          params[:content] = temp_file('another.tgz')
        end

        it 'adds the file' do
          expect { execute_service }
            .to change { Packages::Package.pypi.count }.by(0)
            .and change { Packages::PackageFile.count }.by(1)

          expect(created_package.package_files.map(&:file_name)).to match_array ['another.tgz', 'foo.tgz']
        end
      end
    end
  end
end
