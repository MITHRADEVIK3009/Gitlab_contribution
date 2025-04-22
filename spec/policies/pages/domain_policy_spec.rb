# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Pages::DomainPolicy, feature_category: :pages do
  let_it_be_with_reload(:project) { create(:project) }
  let_it_be(:domain) { create(:pages_domain, project: project) }

  subject { described_class.new(current_user, domain) }

  context 'when user is an admin' do
    let_it_be(:current_user) { create(:admin) }

    it { is_expected.to be_allowed(:read_pages_domain) }
    it { is_expected.to be_allowed(:update_pages_domain) }
  end

  context 'with a regular user' do
    let_it_be(:current_user) { create(:user) }

    allowed_roles = %i[owner maintainer]
    disallowed_roles = Gitlab::Access.sym_options.keys - allowed_roles

    allowed_roles.each do |role|
      context "when the user is a project #{role}" do
        before do
          project.send(:"add_#{role}", current_user)
          # Add explicitly allow the underlying permissions
          allow_next_instance_of(ProjectPolicy) do |policy|
            allow(policy).to receive(:allowed?).with(:read_pages).and_return(true)
            allow(policy).to receive(:allowed?).with(:update_pages).and_return(true)
          end
        end

        it { is_expected.to be_allowed(:read_pages_domain) }
        it { is_expected.to be_allowed(:update_pages_domain) }
      end
    end

    disallowed_roles.each do |role|
      context "when the user is a project #{role}" do
        before do
          project.send(:"add_#{role}", current_user)
        end

        it { is_expected.not_to be_allowed(:read_pages_domain) }
        it { is_expected.not_to be_allowed(:update_pages_domain) }
      end
    end
  end
end
