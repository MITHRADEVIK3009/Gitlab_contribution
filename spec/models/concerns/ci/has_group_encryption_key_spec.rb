# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Ci::HasGroupEncryptionKey, feature_category: :pipeline_composition do
  let_it_be(:main_group) { create(:group) }
  let(:group_encryption_key) { main_group.latest_encryption_key }
  let(:group_key) { group_encryption_key.secret }
  let(:global_key) { variable.send(:global_encryption_key) }
  let(:encryption_key) { variable.send(:encryption_key) }

  describe 'without group' do
    let(:variable) { create(:ci_variable) } # default project is in user namespace

    it 'encrypts variable with global key' do
      expect(encryption_key).to eq(global_key)
      expect(variable.group_encryption_key).to be_nil
      expect(variable.reload.value).to eq('VARIABLE_VALUE')
    end
  end

  describe 'with main group' do
    let_it_be(:project) { create(:project, namespace: main_group) }
    let(:variable) { create(:ci_variable, project: project) }

    context 'with group_encryption_key' do
      before do
        create(:ci_group_encryption_key, group: main_group)
      end

      it 'encrypts variable with group key' do
        expect(encryption_key).to eq(group_key)
        expect(variable.group_encryption_key).to eq(group_encryption_key)
        expect(variable.reload.value).to eq('VARIABLE_VALUE')
      end

      it 'encrypts variable with new key when changed' do
        new_key = create(:ci_group_encryption_key, group: main_group)
        variable.update!(group_encryption_key: new_key)

        expect(encryption_key).to eq(new_key.secret)
        expect(variable.group_encryption_key).to eq(new_key)
        expect(variable.reload.value).to eq('VARIABLE_VALUE')
      end

      context 'and other group_encryption_key' do
        let_it_be(:other_group) { create(:group) }
        let_it_be(:other_project) { create(:project, namespace: other_group) }
        let_it_be(:other_key) { create(:ci_group_encryption_key, group: other_group) }

        it 'encrypts variable with newly assigned group key' do
          variable = build(:ci_variable, project: project)
          variable.attributes = { value: 'my secret', project: other_project }
          variable.save!

          expect(variable.send(:encryption_key)).to eq(other_key.secret)
          expect(variable.group_encryption_key).to eq(other_key)
          expect(variable.reload.value).to eq('my secret')
        end

        it 'encrypts variable created for other project with other group key' do
          variable = other_project.variables.create!(key: 'var1', value: 'my secret')

          expect(variable.group_encryption_key).to eq(other_key)
          expect(variable.reload.value).to eq('my secret')
        end
      end
    end

    context 'with empty group_encryption_key' do
      before do
        main_group.group_encryption_keys.create!
      end

      it 'encrypts variable with global key' do
        expect(encryption_key).to eq(global_key)
        expect(variable.group_encryption_key).to eq(group_encryption_key)
        expect(variable.reload.value).to eq('VARIABLE_VALUE')
      end
    end

    context 'without group_encryption_key' do
      it 'encrypts variable with global key' do
        expect(encryption_key).to eq(global_key)
        expect(variable.group_encryption_key).to be_nil
        expect(variable.reload.value).to eq('VARIABLE_VALUE')
      end
    end
  end

  describe 'with sub group' do
    let_it_be(:group) { create(:group, parent: create(:group, parent: main_group)) }
    let(:variable) { create(:ci_variable, project: create(:project, namespace: group)) }

    context 'with group_encryption_key' do
      before do
        create(:ci_group_encryption_key, group: main_group, created_at: 1.week.ago)
        create(:ci_group_encryption_key, group: main_group)
      end

      it 'encrypts variable with main group key' do
        expect(encryption_key).to eq(group_key)
        expect(variable.group_encryption_key).to eq(group_encryption_key)
        expect(variable.reload.value).to eq('VARIABLE_VALUE')
      end
    end

    context 'without group_encryption_key' do
      it 'encrypts variable with global key' do
        expect(encryption_key).to eq(global_key)
        expect(variable.group_encryption_key).to be_nil
        expect(variable.reload.value).to eq('VARIABLE_VALUE')
      end
    end
  end
end
