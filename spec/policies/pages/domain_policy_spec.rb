# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Pages::DomainPolicy, feature_category: :pages do
  let(:project) { create(:project) }
  let(:domain) { create(:pages_domain, project: project) }

  subject { described_class.new(current_user, domain) }

  context 'when user can update pages' do
    before do
      allow_next_instance_of(described_class) do |instance|
        allow(instance).to receive(:can?).with(:update_pages).and_return(true)
      end
    end

    context 'when user is a maintainer of the project' do
      let(:current_user) { create(:user) }

      before do
        project.add_maintainer(current_user)
      end

      it { is_expected.to be_allowed(:read_pages_domain) }
      it { is_expected.to be_allowed(:update_pages_domain) }
    end

    context 'when user is an admin' do
      let(:current_user) { create(:admin) }

      it { is_expected.to be_allowed(:read_pages_domain) }
      it { is_expected.to be_allowed(:update_pages_domain) }
    end
  end

  context 'when user cannot update pages' do
    before do
      allow_next_instance_of(described_class) do |instance|
        allow(instance).to receive(:can?).with(:update_pages).and_return(false)
      end
    end

    context 'when user is a developer of the project' do
      let(:current_user) { create(:user) }

      before do
        project.add_developer(current_user)
      end

      it { is_expected.not_to be_allowed(:read_pages_domain) }
      it { is_expected.not_to be_allowed(:update_pages_domain) }
    end

    context 'when user is a guest of the project' do
      let(:current_user) { create(:user) }

      before do
        project.add_guest(current_user)
      end

      it { is_expected.not_to be_allowed(:read_pages_domain) }
      it { is_expected.not_to be_allowed(:update_pages_domain) }
    end

    context 'when user is not a member of the project' do
      let(:current_user) { create(:user) }

      it { is_expected.not_to be_allowed(:read_pages_domain) }
      it { is_expected.not_to be_allowed(:update_pages_domain) }
    end
  end

  context 'when user is anonymous' do
    let(:current_user) { nil }

    it { is_expected.not_to be_allowed(:read_pages_domain) }
    it { is_expected.not_to be_allowed(:update_pages_domain) }
  end
end
