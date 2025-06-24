# frozen_string_literal: true

require "spec_helper"

RSpec.describe Types::Namespaces::LinkPaths::GroupNamespaceLinksType, feature_category: :shared do
  include GraphqlHelpers
  using RSpec::Parameterized::TableSyntax

  let_it_be(:user) { create(:user) }

  it_behaves_like "expose all link paths fields for the namespace"

  shared_examples "group namespace link paths values" do
    it_behaves_like "common namespace link paths values"

    where(:field, :value) do
      :issues_list | lazy { "/groups/#{namespace.full_path}/-/issues" }
      :labels_manage | lazy { "/groups/#{namespace.full_path}/-/labels" }
      :new_project | lazy { "/projects/new?namespace_id=#{namespace.id}" }
      :new_comment_template | [{ href: "/-/profile/comment_templates", text: "Your comment templates" }]
    end

    with_them do
      it "expects to return the right value" do
        expect(resolve_field(field, namespace, current_user: user)).to eq(value)
      end
    end
  end

  context "when fetching public group" do
    let_it_be(:namespace) { create(:group, :nested, :public, developers: user) }

    it_behaves_like "group namespace link paths values"
  end

  context "when fetching private group" do
    let_it_be(:namespace) { create(:group, :nested, :private) }

    context "when user is not member of the group" do
      it_behaves_like "group namespace link paths values"
    end

    context "when user is member of the group" do
      before_all do
        namespace.add_developer(user)
      end

      it_behaves_like "group namespace link paths values"
    end
  end

  describe '#new_work_item_email_address' do
    let_it_be(:namespace) { create(:group) }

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
