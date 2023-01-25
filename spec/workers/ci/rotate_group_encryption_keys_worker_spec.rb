# frozen_string_literal: true

require 'spec_helper'

RSpec.describe ::Ci::RotateGroupEncryptionKeysWorker, feature_category: :pipeline_composition do
  let_it_be(:group_encryption_key) { create(:ci_group_encryption_key) }
  let(:group) { group_encryption_key.group }

  subject { described_class.new.perform(group.id) }

  describe '#perform' do
    it 'executes rotate group encryption keys service' do
      expect(Ci::RotateGroupEncryptionKeysService)
        .to receive(:new)
        .with(group: group)
        .and_call_original

      subject
    end

    it_behaves_like 'an idempotent worker' do
      let(:job_args) { [group.id] }
    end
  end
end
