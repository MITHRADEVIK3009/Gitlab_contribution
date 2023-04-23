# frozen_string_literal: true
require 'spec_helper'

RSpec.describe DependencyProxy::Manifest, type: :model, feature_category: :dependency_proxy do
  it_behaves_like 'ttl_expirable'
  it_behaves_like 'destructible', factory: :dependency_proxy_manifest

  it_behaves_like 'updates namespace statistics' do
    let(:statistic_source) { build(:dependency_proxy_manifest, size: 10) }
  end

  describe 'relationships' do
    it { is_expected.to belong_to(:group) }
  end

  describe 'validations' do
    it { is_expected.to validate_presence_of(:group) }
    it { is_expected.to validate_presence_of(:file) }
    it { is_expected.to validate_presence_of(:file_name) }
    it { is_expected.to validate_presence_of(:digest) }
  end

  describe 'scopes' do
    let_it_be(:manifest_one) { create(:dependency_proxy_manifest, file_name: "ADX", created_at: DateTime.new(2020, 1, 1)) }
    let_it_be(:manifest_two) { create(:dependency_proxy_manifest, file_name: "BEY:1", created_at: DateTime.new(2021, 1, 1)) }
    let_it_be(:manifest_three) { create(:dependency_proxy_manifest, file_name: "CFZ:2", created_at: DateTime.new(2022, 1, 1)) }
    let_it_be(:manifests) { [manifest_one, manifest_two, manifest_three] }
    let_it_be(:ids) { manifests.map(&:id) }

    it 'order_id_desc' do
      expect(described_class.where(id: ids).order_id_desc.to_a).to eq [manifest_three, manifest_two, manifest_one]
    end

    context 'order_name' do
      it 'orders by asc' do
        expect(described_class.where(id: ids).order_name(:asc).to_a).to eq [manifest_one, manifest_two, manifest_three]
      end

      it 'orders by desc' do
        expect(described_class.where(id: ids).order_name(:desc).to_a).to eq [manifest_three, manifest_two, manifest_one]
      end
    end

    context 'order_version' do
      it 'orders by asc' do
        expect(described_class.where(id: ids).order_version(:asc).to_a).to eq [manifest_one, manifest_two, manifest_three]
      end

      it 'orders by desc' do
        expect(described_class.where(id: ids).order_version(:desc).to_a).to eq [manifest_three, manifest_two, manifest_one]
      end
    end

    context 'order_created' do
      it 'orders by asc' do
        expect(described_class.where(id: ids).order_created(:asc).to_a).to eq [manifest_one, manifest_two, manifest_three]
      end

      it 'orders by desc' do
        expect(described_class.where(id: ids).order_created(:desc).to_a).to eq [manifest_three, manifest_two, manifest_one]
      end
    end

    context 'filter_by_name' do
      it 'returns item if it begins with search string' do
        expect(described_class.where(id: ids).filter_by_name('A')).to eq [manifest_one]
      end

      it 'returns item if it ends with search string' do
        expect(described_class.where(id: ids).filter_by_name('Y')).to eq [manifest_two]
      end

      it 'returns item if it contains search string' do
        expect(described_class.where(id: ids).filter_by_name('F')).to eq [manifest_three]
      end

      it 'only matches on file name (not the version)' do
        expect(described_class.where(id: ids).filter_by_name('1')).to eq []
      end
    end
    end
  end

  describe 'file is being stored' do
    subject { create(:dependency_proxy_manifest) }

    context 'when existing object has local store' do
      it_behaves_like 'mounted file in local store'
    end

    context 'when direct upload is enabled' do
      before do
        stub_dependency_proxy_object_storage(direct_upload: true)
      end

      it_behaves_like 'mounted file in object store'
    end
  end

  describe '.find_by_file_name_or_digest' do
    let_it_be(:file_name) { 'foo' }
    let_it_be(:digest) { 'bar' }

    subject { DependencyProxy::Manifest.find_by_file_name_or_digest(file_name: file_name, digest: digest) }

    context 'no manifest exists' do
      it { is_expected.to be_nil }
    end

    context 'manifest exists and matches file_name' do
      let_it_be(:dependency_proxy_manifest) { create(:dependency_proxy_manifest) }
      let_it_be(:file_name) { dependency_proxy_manifest.file_name }

      it { is_expected.to eq(dependency_proxy_manifest) }
    end

    context 'manifest exists and matches digest' do
      let_it_be(:dependency_proxy_manifest) { create(:dependency_proxy_manifest) }
      let_it_be(:digest) { dependency_proxy_manifest.digest }

      it { is_expected.to eq(dependency_proxy_manifest) }
    end
  end

  describe 'order_by' do
    let_it_be(:manifest_one) { create(:dependency_proxy_manifest, file_name: "A", created_at: DateTime.new(2020, 1, 1)) }
    let_it_be(:manifest_two) { create(:dependency_proxy_manifest, file_name: "B:1", created_at: DateTime.new(2021, 1, 1)) }
    let_it_be(:manifest_three) { create(:dependency_proxy_manifest, file_name: "C:2", created_at: DateTime.new(2022, 1, 1)) }
    let_it_be(:manifests) { [manifest_one, manifest_two, manifest_three] }
    let_it_be(:ids) { manifests.map(&:id) }

    it ':name_asc orders by name ascending' do
      expect(described_class.where(id: ids).order_by(:name_asc).to_a).to eq [manifest_one, manifest_two, manifest_three]
    end

    it ':name_desc orders by name desc' do
      expect(described_class.where(id: ids).order_by(:name_desc).to_a).to eq [manifest_three, manifest_two, manifest_one]
    end

    it ':version_asc orders by version ascending' do
      expect(described_class.where(id: ids).order_by(:version_asc).to_a).to eq [manifest_one, manifest_two, manifest_three]
    end

    it ':version_desc orders by version descending' do
      expect(described_class.where(id: ids).order_by(:version_desc).to_a).to eq [manifest_three, manifest_two, manifest_one]
    end

    it ':created_asc orders by created_date ascending' do
      expect(described_class.where(id: ids).order_by(:created_asc).to_a).to eq [manifest_one, manifest_two, manifest_three]
    end

    it ':created_desc orders by created_date ascending' do
      expect(described_class.where(id: ids).order_by(:created_desc).to_a).to eq [manifest_three, manifest_two, manifest_one]
    end
  end
end
