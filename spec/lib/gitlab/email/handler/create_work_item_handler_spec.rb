# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Email::Handler::CreateWorkItemHandler, feature_category: :team_planning do
  include_context 'email shared context'
  let_it_be(:user) do
    create(
      :user,
      email: 'jake@adventuretime.ooo',
      incoming_email_token: 'auth_token'
    )
  end

  let!(:project) { create(:project, path: 'gitlabhq') }
  let!(:namespace) { project.project_namespace }
  let(:email_raw) { email_fixture('emails/valid_new_work_item.eml') }

  before do
    stub_incoming_email_setting(enabled: true, address: "incoming+%{key}@appmail.adventuretime.ooo")
    stub_config_setting(host: 'localhost')
  end

  # Create custom shared examples for work item handlers since they work with namespaces, not projects
  RSpec.shared_examples 'work item reply processing shared examples' do
    context 'when the user could not be found' do
      before do
        user.destroy!
      end

      it 'raises a UserNotFoundError' do
        expect { receiver.execute }.to raise_error(Gitlab::Email::UserNotFoundError)
      end
    end

    context 'when the user is not authorized to the namespace' do
      before do
        project.update_attribute(:visibility_level, Project::PRIVATE)
      end

      it 'raises a UserNotAuthorizedError' do
        expect { receiver.execute }.to raise_error(Gitlab::Email::UserNotAuthorizedError)
      end
    end
  end

  it_behaves_like 'work item reply processing shared examples'

  context "when email key" do
    let(:mail) { Mail::Message.new(email_raw) }

    it "matches the work item format" do
      handler = described_class.new(mail,
        "#{namespace.full_path_slug}-#{namespace.id}-#{user.incoming_email_token}-work-item")

      expect(handler.instance_variable_get(:@namespace_id)).to eq namespace.id
      expect(handler.instance_variable_get(:@namespace_slug)).to eq namespace.full_path_slug
      expect(handler.instance_variable_get(:@incoming_email_token)).to eq user.incoming_email_token
      expect(handler.can_handle?).to be_truthy
    end

    it "doesn't match invalid format" do
      handler = described_class.new(mail, "gitlabhq-something+invalid")

      expect(handler.can_handle?).to be_falsey
    end

    it "doesn't match when mail_key contains slash" do
      handler = described_class.new(mail,
        "#{namespace.full_path_slug}/#{namespace.id}-#{user.incoming_email_token}-work-item")

      expect(handler.can_handle?).to be_falsey
    end
  end

  context "when everything is fine" do
    before do
      project.add_developer(user)
    end

    shared_examples "a new work item" do
      it "creates a new work item" do
        setup_attachment

        expect { receiver.execute }.to change { project.work_items.count }.by(1)
        work_item = project.work_items.last

        expect(work_item.author).to eq(user)
        expect(work_item.title).to eq('New Work Item by email')
        expect(work_item.description).to include('reply by email')
        expect(work_item.description).to include(markdown)
      end
    end

    it_behaves_like "a new work item"

    context "when the reply is blank" do
      let(:email_raw) { email_fixture("emails/valid_new_work_item_empty.eml") }

      it "creates a new work item" do
        expect { receiver.execute }.to change { project.work_items.count }.by(1)
        work_item = project.work_items.last

        expect(work_item.author).to eq(user)
        expect(work_item.title).to eq('New Work Item by email')
        expect(work_item.description).to eq('')
      end
    end

    context "when there are quotes in email" do
      let(:email_raw) { email_fixture("emails/valid_new_work_item_with_quote.eml") }

      it "creates a new work item" do
        expect { receiver.execute }.to change { project.work_items.count }.by(1)
        work_item = project.work_items.last

        expect(work_item.author).to eq(user)
        expect(work_item.title).to eq('New Work Item by email')
        expect(work_item.description).to include('reply by email')
        expect(work_item.description).to include('> this is a quote')
      end
    end
  end

  context 'when all lines of email are quotes' do
    let(:email_raw) { email_fixture('emails/valid_new_work_item_with_only_quotes.eml') }

    before do
      project.add_developer(user)
    end

    it 'creates work item with correct body' do
      receiver.execute

      work_item = WorkItem.last
      expect(work_item.description).to include('This email has been forwarded without new content.')
    end
  end

  context "when something is wrong" do
    context "when the work item could not be saved" do
      before do
        project.add_developer(user)
        allow_next_instance_of(::WorkItems::CreateService) do |service|
          allow(service).to receive(:execute).and_return(
            ServiceResponse.error(message: 'Validation failed', reason: :unprocessable_entity)
          )
        end
      end

      it "raises an InvalidWorkItemError" do
        expect { receiver.execute }.to raise_error(Gitlab::Email::InvalidWorkItemError, /Validation failed/)
      end
    end

    context "when we can't find the incoming_email_token" do
      let(:email_raw) { email_fixture("emails/wrong_work_item_incoming_email_token.eml") }

      it "raises an UserNotFoundError" do
        expect { receiver.execute }.to raise_error(Gitlab::Email::UserNotFoundError)
      end
    end

    context "when project is private" do
      let(:project) { create(:project, :private) }
      let(:namespace) { project.project_namespace }

      it "raises a UserNotAuthorizedError if the user is not a member" do
        expect { receiver.execute }.to raise_error(Gitlab::Email::UserNotAuthorizedError)
      end
    end

    context 'when namespace ID is invalid' do
      it 'raises a NamespaceNotFound' do
        handler = described_class.new(email_raw,
          "#{namespace.full_path_slug}-#{Gitlab::Database::MAX_INT_VALUE}-#{user.incoming_email_token}-work-item")

        expect { handler.execute }.to raise_error(Gitlab::Email::NamespaceNotFound)
      end
    end

    context 'when namespace does not exist' do
      it 'raises a NamespaceNotFound' do
        handler = described_class.new(email_raw,
          "#{namespace.full_path_slug}-999999-#{user.incoming_email_token}-work-item")

        expect { handler.execute }.to raise_error(Gitlab::Email::NamespaceNotFound)
      end
    end

    context 'when namespace slug does not match' do
      it 'raises a NamespaceNotFound' do
        handler = described_class.new(email_raw, "wrongslug-#{namespace.id}-#{user.incoming_email_token}-work-item")

        expect { handler.execute }.to raise_error(Gitlab::Email::NamespaceNotFound)
      end
    end

    it 'raises a RateLimitedService::RateLimitedError' do
      project.add_developer(user)
      allow(::Gitlab::ApplicationRateLimiter).to receive(:throttled?).and_return(true)

      setup_attachment
      expect do
        receiver.execute
      end.to raise_error(RateLimitedService::RateLimitedError,
        _('This endpoint has been requested too many times. Try again later.'))
    end
  end

  # Test cases based on EE::Namespaces::GroupProjectNamespaceSharedPolicy
  context 'when EE policy permissions are enabled' do
    let(:group) { create(:group, :private) }
    let(:namespace) { group }

    context 'when user has epic creation permission' do
      before do
        group.add_reporter(user)
        stub_licensed_features(epics: true)
      end

      it 'grants work item creation permission through epic creation rule' do
        # Based on: rule { can?(:create_epic) }.policy do enable :create_work_item end
        expect { receiver.execute }.to change { group.work_items.count }.by(1)

        work_item = group.work_items.last
        expect(work_item.author).to eq(user)
        expect(work_item.title).to eq('New Work Item by email')
      end
    end

    context 'when OKRs feature is enabled' do
      let!(:objective_type) { create(:work_item_type, :objective, namespace: group) }
      let!(:key_result_type) { create(:work_item_type, :key_result, namespace: group) }

      before do
        group.add_reporter(user)
        stub_licensed_features(epics: true, okrs: true)
        stub_feature_flags(okrs_mvc: true)
      end

      it 'enables objective and key_result creation when OKRs are available' do
        # Based on: rule { can?(:create_work_item) & okrs_enabled }.policy do
        #   enable :create_objective
        #   enable :create_key_result
        # end

        # User should be able to create work items due to epic creation permission
        expect(Ability.allowed?(user, :create_work_item, group)).to be_truthy
        expect(Ability.allowed?(user, :create_objective, group)).to be_truthy
        expect(Ability.allowed?(user, :create_key_result, group)).to be_truthy

        expect { receiver.execute }.to change { group.work_items.count }.by(1)

        work_item = group.work_items.last
        expect(work_item.author).to eq(user)
        expect(work_item.namespace).to eq(group)
      end
    end

    context 'when OKRs feature is disabled' do
      before do
        group.add_reporter(user)
        stub_licensed_features(epics: true, okrs: false)
      end

      it 'does not enable objective and key_result creation' do
        # User should still be able to create work items due to epic creation permission
        expect(Ability.allowed?(user, :create_work_item, group)).to be_truthy
        # But not OKR-specific types when feature is disabled
        expect(Ability.allowed?(user, :create_objective, group)).to be_falsey
        expect(Ability.allowed?(user, :create_key_result, group)).to be_falsey

        expect { receiver.execute }.to change { group.work_items.count }.by(1)
      end
    end

    context 'when user has work item creation permission' do
      before do
        group.add_reporter(user)
        stub_licensed_features(epics: true)
      end

      it 'enables task creation through base work item permission' do
        # Based on: rule { can?(:create_work_item) }.enable :create_task
        expect(Ability.allowed?(user, :create_work_item, group)).to be_truthy
        expect(Ability.allowed?(user, :create_task, group)).to be_truthy

        expect { receiver.execute }.to change { group.work_items.count }.by(1)

        work_item = group.work_items.last
        expect(work_item.author).to eq(user)
        expect(work_item.namespace).to eq(group)
      end
    end

    context 'when user lacks epic creation permission' do
      before do
        # Guest role doesn't have epic creation permission
        group.add_guest(user)
        stub_licensed_features(epics: true)
      end

      it 'does not grant work item creation permission' do
        expect(Ability.allowed?(user, :create_epic, group)).to be_falsey
        expect(Ability.allowed?(user, :create_work_item, group)).to be_falsey

        expect { receiver.execute }.to raise_error(Gitlab::Email::UserNotAuthorizedError)
      end
    end
  end

  describe '#author' do
    it 'returns the user for the token' do
      mail = Mail::Message.new(email_raw)
      handler = described_class.new(mail,
        "#{namespace.full_path_slug}-#{namespace.id}-#{user.incoming_email_token}-work-item")

      expect(handler.author).to eq(user)
    end

    it 'returns nil for invalid token' do
      mail = Mail::Message.new(email_raw)
      handler = described_class.new(mail, "#{namespace.full_path_slug}-#{namespace.id}-invalid_token-work-item")

      expect(handler.author).to be_nil
    end
  end

  describe '#metrics_event' do
    it 'returns the correct metrics event' do
      mail = Mail::Message.new(email_raw)
      handler = described_class.new(mail,
        "#{namespace.full_path_slug}-#{namespace.id}-#{user.incoming_email_token}-work-item")

      expect(handler.metrics_event).to eq(:receive_email_create_work_item)
    end
  end

  context 'when user has permission to create work items' do
    before do
      project.add_developer(user)
    end

    it 'creates a work item' do
      expect { receiver.execute }.to change { project.work_items.count }.by(1)

      work_item = project.work_items.last
      expect(work_item.author).to eq(user)
      expect(work_item.title).to eq('New Work Item by email')
    end
  end

  context 'when user does not have permission to create work items' do
    it 'raises UserNotAuthorizedError' do
      expect { receiver.execute }.to raise_error(Gitlab::Email::UserNotAuthorizedError)
    end
  end

  def email_fixture(path)
    fixture_file(path)
      .gsub('namespace_id', namespace.id.to_s)
      .gsub('namespace_slug', namespace.full_path_slug)
  end
end
