# frozen_string_literal: true

require 'spec_helper'

RSpec.describe ::Ci::RotateProjectEncryptionKeysWorker, feature_category: :pipeline_composition do
  let_it_be(:group) { create(:group) }
  let_it_be(:group_encryption_key) { create(:ci_group_encryption_key, group: group) }
  let_it_be(:project) { create(:project, group: group) }

  subject { described_class.new.perform(project.id) }

  describe '#perform' do
    it 'executes rotate project encryption keys service' do
      expect(Ci::RotateProjectEncryptionKeysService)
        .to receive(:new)
        .with(project)
        .and_call_original

      subject
    end

    it_behaves_like 'an idempotent worker' do
      let(:job_args) { [project.id] }
    end
  end
end
