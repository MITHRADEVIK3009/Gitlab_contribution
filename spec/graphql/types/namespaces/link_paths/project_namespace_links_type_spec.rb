# frozen_string_literal: true

require "spec_helper"

RSpec.describe Types::Namespaces::LinkPaths::ProjectNamespaceLinksType, feature_category: :shared do
  include GraphqlHelpers
  using RSpec::Parameterized::TableSyntax

  let_it_be(:user) { create(:user) }

  subject(:type) { described_class.resolve_type(namespace, {}) }

  it_behaves_like "expose all link paths fields for the namespace"

  shared_examples "project namespace link paths values" do
    it_behaves_like "common namespace link paths values"

    where(:field, :value) do
      :issues_list | lazy { "/#{namespace.full_path}/-/issues" }
      :labels_manage | lazy { "/#{namespace.full_path}/-/labels" }
      :new_project | lazy { "/projects/new?namespace_id=#{group.id}" }
      :new_comment_template | [{ href: "/-/profile/comment_templates", text: "Your comment templates" }]
      :contribution_guide_path | nil
    end

    with_them do
      it { expect(resolve_field(field, namespace, current_user: user)).to eq(value) }
    end
  end

  context "when fetching public project" do
    let_it_be(:group) { create(:group, :nested, :public) }
    let_it_be(:project) { create(:project, :public, group: group) }
    let_it_be(:namespace) { project.project_namespace }

    it_behaves_like "project namespace link paths values"
  end

  context "when fetching private project" do
    let_it_be(:group) { create(:group, :nested, :private) }
    let_it_be(:project) { create(:project, :private, group: group) }
    let_it_be(:namespace) { project.project_namespace }

    context "when user is not a member of the project" do
      it_behaves_like "project namespace link paths values"
    end

    context "when user is a member of the project" do
      before_all do
        project.add_developer(user)
      end

      it_behaves_like "project namespace link paths values"
    end
  end

  describe '#contribution_guide_path' do
    let_it_be(:group) { create(:group, :public) }
    let_it_be(:project) { create(:project, :public, group: group) }
    let_it_be(:namespace) { project.project_namespace }

    context 'when contribution guide exists' do
      before do
        contribution_guide = instance_double(Gitlab::Git::Tree, name: 'CONTRIBUTING.md')
        allow(project.repository).to receive(:contribution_guide).and_return(contribution_guide)
        allow(project).to receive(:default_branch).and_return('main')
      end

      it 'returns the contribution guide path' do
        expected_path = "/#{project.full_path}/-/blob/main/CONTRIBUTING.md"

        expect(resolve_field(:contribution_guide_path, namespace, current_user: user)).to eq(expected_path)
      end
    end

    context 'when contribution guide does not exist' do
      before do
        allow(project.repository).to receive(:contribution_guide).and_return(nil)
      end

      it 'returns nil' do
        expect(resolve_field(:contribution_guide_path, namespace, current_user: user)).to be_nil
      end
    end

    context 'when project does not exist' do
      let(:namespace) { build(:project_namespace) }

      before do
        allow(namespace).to receive(:project).and_return(nil)
      end

      it 'returns nil' do
        expect(resolve_field(:contribution_guide_path, namespace, current_user: user)).to be_nil
      end
    end

    context 'when repository does not exist' do
      before do
        allow(project).to receive(:repository).and_return(nil)
      end

      it 'returns nil' do
        expect(resolve_field(:contribution_guide_path, namespace, current_user: user)).to be_nil
      end
    end
  end

  describe '#new_work_item_email_address' do
    let_it_be(:group) { create(:group) }
    let_it_be(:project) { create(:project, group: group) }
    let_it_be(:namespace) { project.project_namespace }

    context 'when work item creation via email is supported' do
      before do
        allow(Gitlab::Email::IncomingEmail).to receive(:supports_work_item_creation?).and_return(true)
      end

      context 'when user has incoming email token' do
        before do
          user.ensure_incoming_email_token!
        end

        it 'returns the work item email address' do
          expected_address = "incoming+#{namespace.full_path_slug}-#{namespace.id}-" \
            "#{user.incoming_email_token}-work-item@localhost.com"
          allow(Gitlab::Email::IncomingEmail).to receive(:reply_address)
            .with("#{namespace.full_path_slug}-#{namespace.id}-#{user.incoming_email_token}-work-item")
            .and_return(expected_address)

          expect(resolve_field(:new_work_item_email_address, namespace, current_user: user)).to eq(expected_address)
        end
      end

      context 'when user does not have incoming email token' do
        before do
          user.update!(incoming_email_token: nil)
        end

        it 'generates and returns the work item email address' do
          expected_address = "incoming+#{namespace.full_path_slug}-#{namespace.id}-" \
            "#{user.incoming_email_token}-work-item@localhost.com"
          allow(Gitlab::Email::IncomingEmail).to receive(:reply_address)
            .with("#{namespace.full_path_slug}-#{namespace.id}-#{user.incoming_email_token}-work-item")
            .and_return(expected_address)

          expect(resolve_field(:new_work_item_email_address, namespace, current_user: user)).to eq(expected_address)
          expect(user.reload.incoming_email_token).to be_present
        end
      end
    end

    context 'when work item creation via email is not supported' do
      before do
        allow(Gitlab::Email::IncomingEmail).to receive(:supports_work_item_creation?).and_return(false)
      end

      it 'returns nil' do
        expect(resolve_field(:new_work_item_email_address, namespace, current_user: user)).to be_nil
      end
    end

    context 'when user is nil' do
      it 'returns nil' do
        expect(resolve_field(:new_work_item_email_address, namespace, current_user: nil)).to be_nil
      end
    end
  end
end
