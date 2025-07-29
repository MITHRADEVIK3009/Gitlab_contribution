# frozen_string_literal: true

require 'spec_helper'

RSpec.describe EE::Namespace do
  describe '#elastic_namespace_ancestry' do
    let_it_be(:root_group) { create(:group) }
    let_it_be(:subgroup) { create(:group, parent: root_group) }
    let_it_be(:sub_subgroup) { create(:group, parent: subgroup) }

    it 'returns ancestry with start-of-string anchor for root group' do
      expect(root_group.elastic_namespace_ancestry).to eq("^#{root_group.id}-")
    end

    it 'returns ancestry with start-of-string anchor for subgroup' do
      expected = "^#{root_group.id}-#{subgroup.id}-"
      expect(subgroup.elastic_namespace_ancestry).to eq(expected)
    end

    it 'returns ancestry with start-of-string anchor for sub-subgroup' do
      expected = "^#{root_group.id}-#{subgroup.id}-#{sub_subgroup.id}-"
      expect(sub_subgroup.elastic_namespace_ancestry).to eq(expected)
    end

    it 'ensures the start-of-string anchor is only added once' do
      ancestry = sub_subgroup.elastic_namespace_ancestry
      expect(ancestry.count('^')).to eq(1)
      expect(ancestry).to start_with('^')
    end
  end
end
