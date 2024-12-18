# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Auth::ContainerRegistryAuthenticationService, feature_category: :container_registry do
  include AdminModeHelper

  let_it_be(:project) { create(:project, namespace: create(:group)) }
  let_it_be(:container_repository) { create(:container_repository, project: project) }
  let(:service) { described_class.new(user, project, authentication_abilities).tap { |s| s.params = params } }
  let_it_be(:user) { create(:user) }
  let(:params) { { scopes: ['repository:path:push'] } }
  let(:authentication_abilities) { [:read_container_image, :create_container_image] }
  let(:authentication_result) { service.execute(authentication_abilities: authentication_abilities) }

  it_behaves_like 'a container registry auth service'

  describe '#execute' do
    # subject { service.execute(authentication_abilities: authentication_abilities) }

    context 'when repository is delete scheduled' do
      before do
        allow(container_repository).to receive(:delete_scheduled?).and_return(true)
        allow_next_instance_of(ContainerRegistry::Path) do |instance|
          allow(instance).to receive(:repository_project).and_return(project)
        end
        allow(project.container_repositories).to receive(:find_by).and_return(container_repository)
      end

      context 'when pushing to the repository' do
        let(:authentication_abilities) { [:create_container_image] }

        it 'denies access with appropriate error message' do
          expect(authentication_result).to include(
            status: :error,
            message: "You can't push tags to this container repository. It has been scheduled for removal."
          )
        end
      end

      context 'when pulling from the repository' do
        let(:authentication_abilities) { [:read_container_image] }

        it 'allows access' do
          expect(authentication_result).to include(:token)
        end
      end
    end

    context 'when repository is not delete scheduled' do
      before do
        allow(container_repository).to receive(:delete_scheduled?).and_return(false)
        allow_next_instance_of(ContainerRegistry::Path) do |instance|
          allow(instance).to receive(:repository_project).and_return(project)
        end
        allow(project.container_repositories).to receive(:find_by).and_return(container_repository)
      end

      context 'when pushing to the repository' do
        let(:authentication_abilities) { [:create_container_image] }

        it 'allows access' do
          expect(authentication_result).to include(:token)
        end
      end

      context 'when pulling from the repository' do
        let(:authentication_abilities) { [:read_container_image] }

        it 'allows access' do
          expect(authentication_result).to include(:token)
        end
      end
    end
  end
end
