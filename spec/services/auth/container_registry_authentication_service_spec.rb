# frozen_string_literal: true

# spec/services/auth/container_registry_authentication_service_spec.rb

require 'spec_helper'

RSpec.describe Auth::ContainerRegistryAuthenticationService, feature_category: :container_registry do
  let_it_be(:user) { create(:user) }
  let_it_be(:project) { create(:project) }
  let_it_be(:container_repository) { create(:container_repository, project: project) }

  let(:authentication_abilities) { [:read_container_image, :write_container_image] }
  let(:service) { described_class.new(user, container_repository, authentication_abilities) }

  describe '#execute', feature_category: :container_registry do
    subject { service.execute(authentication_abilities: abilities) }

    let(:abilities) { %w[pull push] }

    before do
      allow(service).to receive_messages(registry: double(enabled: true), has_registry_ability?: true, # rubocop:disable RSpec/VerifiedDoubles,Style/InlineDisableAnnotation
        repository_path_push_protected?: false, authorized_token: double(encoded: 'encoded_token'), scopes: [{ actions: abilities, name: 'test/repo' }], current_user: double, project: double) # rubocop:disable RSpec/VerifiedDoubles,Style/InlineDisableAnnotation
    end

    context 'when container repository is delete scheduled', feature_category: :container_registry do
      before do
        allow(service).to receive(:repository_delete_scheduled?).and_return(true)
      end

      it 'denies access for push operation' do
        result = subject # rubocop:disable RSpec/NamedSubject,Style/InlineDisableAnnotation

        expect(result[:status]).to eq(:error)
        expect(result[:http_status]).to eq(403)
        expect(result[:message]).to eq("You can't push tags to this container repository. It has been scheduled for removal.") # rubocop:disable Layout/LineLength,Style/InlineDisableAnnotation,Lint/RedundantCopDisableDirective
      end

      it 'allows access for pull operation' do
        allow(service).to receive(:scopes).and_return([{ actions: ['pull'] }])

        result = subject # rubocop:disable RSpec/NamedSubject,Style/InlineDisableAnnotation

        expect(result[:token]).to eq('encoded_token')
      end
    end

    context 'when container repository is not delete scheduled', feature_category: :container_registry do
      before do
        allow(service).to receive(:repository_delete_scheduled?).and_return(false)
      end

      it 'allows access for push operation' do
        result = subject # rubocop:disable RSpec/NamedSubject,Style/InlineDisableAnnotation

        expect(result[:token]).to eq('encoded_token')
      end
    end

    context 'when registry is not enabled', feature_category: :container_registry do
      before do
        allow(service).to receive(:registry).and_return(double(enabled: false)) # rubocop:disable RSpec/VerifiedDoubles,Style/InlineDisableAnnotation
      end

      it 'returns an error' do
        result = subject # rubocop:disable RSpec/NamedSubject,Style/InlineDisableAnnotation

        expect(result[:status]).to eq(:error)
        expect(result[:http_status]).to eq(404)
        expect(result[:message]).to eq('registry not enabled')
      end
    end

    context 'when user does not have registry ability', feature_category: :container_registry do
      before do
        allow(service).to receive(:has_registry_ability?).and_return(false)
      end

      it 'returns an error' do
        result = subject # rubocop:disable RSpec/NamedSubject,Style/InlineDisableAnnotation

        expect(result[:status]).to eq(:error)
        expect(result[:http_status]).to eq(403)
        expect(result[:message]).to eq('access forbidden')
      end
    end

    context 'when repository path is push protected', feature_category: :container_registry do
      before do
        allow(service).to receive(:repository_path_push_protected?).and_return(true)
      end

      it 'returns an error' do
        result = subject # rubocop:disable RSpec/NamedSubject,Style/InlineDisableAnnotation

        expect(result[:status]).to eq(:error)
        expect(result[:http_status]).to eq(403)
        expect(result[:message]).to eq('Pushing to protected repository path forbidden')
      end
    end
  end
end
