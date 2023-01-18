# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Ci::GroupEncryptionKey, feature_category: :pipeline_composition do
  let(:group) { create(:group) }

  subject { build(:ci_group_encryption_key, group: group) }

  it { is_expected.to have_many(:variables).class_name('Ci::Variable') }
  it { is_expected.to have_many(:group_variables).class_name('Ci::GroupVariable') }
  it { is_expected.to have_many(:job_variables).class_name('Ci::JobVariable') }
  it { is_expected.to have_many(:pipeline_variables).class_name('Ci::PipelineVariable') }
  it { is_expected.to have_many(:pipeline_schedule_variables).class_name('Ci::PipelineScheduleVariable') }

  it { is_expected.to validate_length_of(:secret).is_at_least(32).allow_blank }

  it 'encrypts and decrypts secret' do
    subject.secret = 'my_secret'
    expect(subject.secret).to eq('my_secret')
    expect(subject.encrypted_secret).not_to eq('my_secret')
  end

  it 'accepts nil secret' do
    subject.secret = nil
    expect(subject.secret).to be_nil
    expect(subject.encrypted_secret).to be_nil
  end

  it 'accepts empty secret' do
    subject.secret = ''
    expect(subject.secret).to eq('')
    expect(subject.encrypted_secret).to eq('')
  end

  it 'is found with group.latest_encryption_key' do
    create(:ci_group_encryption_key, group: group, created_at: 1.month.ago)
    subject.save!

    expect(group.latest_encryption_key).to eq(subject)
  end

  it 'is invalid for subgroups' do
    subject.group = build(:group, parent: group)

    is_expected.not_to be_valid
  end

  it 'schedules worker after creation' do
    expect { subject.save! }.to change { Ci::RotateGroupEncryptionKeysWorker.jobs.size }.by(1)
  end

  describe '#used?' do
    before do
      subject.save!
    end

    it 'is true when variables exist' do
      create(:ci_group_variable, group: group)

      is_expected.to be_used
    end

    it 'is false when no variables exist' do
      is_expected.not_to be_used
    end
  end
end
