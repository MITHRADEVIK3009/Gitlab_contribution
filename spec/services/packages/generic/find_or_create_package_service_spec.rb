# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Packages::Generic::FindOrCreatePackageService, feature_category: :package_registry do
  let_it_be(:project) { create(:project) }
  let_it_be(:user) { project.owner }
  let_it_be(:ci_build) { create(:ci_build, :running, user: user) }

  let_it_be(:params) do
    {
      name: 'mypackage',
      version: '0.0.1'
    }
  end

  let(:service) { described_class.new(project, user, params) }

  subject(:response) { service.execute }

  it_behaves_like 'returning a success service response'
  it { is_expected.to have_attributes(payload: { package: be_a(Packages::Generic::Package) }) }

  describe '#execute' do
    context 'when packages does not exist yet' do
      it 'creates package' do
        expect { response }.to change { project.packages.generic.count }.by(1)

        expect(project.packages.generic.last).to have_attributes(
          creator: user,
          name: 'mypackage',
          version: '0.0.1',
          last_build_info: nil
        )
      end

      context 'with given CI job' do
        let(:params) { super().merge(build: ci_build) }

        it 'creates package and package build info when build is provided' do
          expect { response }.to change { project.packages.generic.count }.by(1)

          expect(project.packages.generic.last).to have_attributes(
            creator: user,
            name: 'mypackage',
            version: '0.0.1',
            last_build_info: have_attributes(pipeline: ci_build.pipeline)
          )
        end
      end
    end

    context 'when packages already exists' do
      let!(:package) { project.packages.generic.create!(name: 'mypackage', version: '0.0.1') }

      context 'when package was created manually' do
        context 'with build is provided' do
          let(:params) { super().merge(build: ci_build) }

          it 'finds the package' do
            expect(response).to have_attributes(payload: { package: package })
            expect(package.reload.last_build_info).to be_nil
          end

          it 'does not create package build info even if build is provided' do
            expect { response }.not_to change { project.packages.generic.count }
          end
        end
      end

      context 'when package was created by pipeline' do
        let(:pipeline) { create(:ci_pipeline, project: project) }

        before do
          package.build_infos.create!(pipeline: pipeline)
        end

        context 'with build is provided' do
          let(:params) { super().merge(build: ci_build) }

          it 'finds the package' do
            expect(response).to have_attributes(payload: { package: package })
            expect(package.reload.last_build_info).to be_nil
          end

          it 'does not create package build info even if build is provided' do
            expect { response }.not_to change { project.packages.generic.count }
          end
        end
      end

      context 'when a pending_destruction package exists', :aggregate_failures do
        let!(:package) { project.packages.generic.create!(params.merge(status: :pending_destruction)) }

        it 'creates a new package' do
          expect { response }.to change { project.packages.generic.count }.by(1)

          expect(project.packages.generic.last).to have_attributes(
            creator: user,
            name: 'mypackage',
            version: '0.0.1',
            last_build_info: nil
          )
        end
      end
    end

    context 'when user is no project member' do
      let_it_be(:user) { create(:user) }

      it_behaves_like 'returning an error service response', message: 'Unauthorized'
    end
  end
end
