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
end
