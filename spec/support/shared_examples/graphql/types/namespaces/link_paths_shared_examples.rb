# frozen_string_literal: true

require "spec_helper"

RSpec.shared_examples "expose all link paths fields for the namespace" do
  include GraphqlHelpers

  specify do
    expected_fields = %i[
      contributionGuidePath
      issuesList
      labelsManage
      newCommentTemplate
      newProject
      register
      reportAbuse
      signIn
      newWorkItemEmailAddress
    ]

    if Gitlab.ee?
      expected_fields.push(*%i[
        epicsList
        groupIssues
        labelsFetch
      ])
    end

    expect(described_class).to have_graphql_fields(*expected_fields)
  end
end

RSpec.shared_examples "common namespace link paths values" do
  include GraphqlHelpers
  using RSpec::Parameterized::TableSyntax

  where(:field, :value) do
    :register | "/users/sign_up?redirect_to_referer=yes"
    :report_abuse | "/-/abuse_reports/add_category"
    :sign_in | "/users/sign_in?redirect_to_referer=yes"
  end

  with_them do
    it { expect(resolve_field(field, namespace, current_user: user)).to eq(value) }
  end
end

RSpec.shared_examples "new work item email address behavior" do
  include GraphqlHelpers

  describe '#new_work_item_email_address' do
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
