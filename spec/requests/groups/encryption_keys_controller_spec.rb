# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Groups::EncryptionKeysController, feature_category: :pipeline_composition do
  let_it_be(:group) { create(:group) }
  let_it_be(:user) { create(:user) }

  let(:access_level) { :owner }

  before do
    sign_in(user)
    group.add_member(user, access_level)
  end

  describe 'PATCH #update' do
    let(:encryption_key) { 'my secret encryption key nobody else knows' }

    subject do
      patch group_encryption_keys_url(group, encryption_key: encryption_key)
      response
    end

    context 'with valid encryption key' do
      it 'creates new encryption key if none exists' do
        expect { subject }.to change { Ci::GroupEncryptionKey.count }.by(1)
      end

      it 'creates new encryption key if previous exists' do
        create(:ci_group_encryption_key, group: group)
        expect { subject }.to change { Ci::GroupEncryptionKey.count }.by(1)
      end

      it { is_expected.to redirect_to(group_settings_ci_cd_path) }

      it 'returns a flash notice' do
        subject

        expect(flash[:notice]).to eq('Encryption key was updated for the group')
      end
    end

    context 'with empty encryption key' do
      let(:encryption_key) { '' }

      it 'creates new encryption key if none exists' do
        expect { subject }.to change { Ci::GroupEncryptionKey.count }.by(1)
      end

      it 'creates new encryption key if previous exists' do
        create(:ci_group_encryption_key, group: group)
        expect { subject }.to change { Ci::GroupEncryptionKey.count }.by(1)
      end
    end

    context 'with invalid encryption key' do
      let(:encryption_key) { '123' }

      it 'does not create encryption key' do
        expect { subject }.not_to change { Ci::GroupEncryptionKey.count }
      end

      it 'returns a flash alert' do
        subject

        expect(flash[:alert]).to eq("There was a problem updating the encyrption key. " \
                                    "Please make sure it has a minimum length of 32 characters.")
      end
    end

    context 'for subgroup' do
      let(:group) { create(:group, parent: create(:group)) }

      it 'does not create encryption key' do
        expect { subject }.not_to change { Ci::GroupEncryptionKey.count }
      end

      it 'returns a flash alert' do
        subject

        expect(flash[:alert]).to eq("There was a problem updating the encyrption key. " \
                                    "Please make sure it has a minimum length of 32 characters.")
      end
    end

    context 'when the user is a maintainer' do
      let(:access_level) { :maintainer }
      let(:variables_attributes) do
        [{ id: variable.id, key: 'new_key' }]
      end

      it 'returns not found response' do
        subject

        expect(response).to have_gitlab_http_status(:not_found)
      end
    end
  end
end
