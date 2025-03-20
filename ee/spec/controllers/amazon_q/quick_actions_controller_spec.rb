# frozen_string_literal: true

require 'spec_helper'

RSpec.describe AmazonQ::QuickActionsController, feature_category: :ai_agents do
  let(:amazon_q_create_path) { '/-/amazon_q/create' }
  let(:amazon_q_fix_path) { '/-/amazon_q/fix' }

  let_it_be(:project) { create(:project, :repository) }
  let_it_be(:user) { create(:user) }
  let_it_be(:merge_request) { create(:merge_request, source_project: project) }
  let_it_be(:note) { create(:note, project: project, noteable: merge_request) }

  before_all do
    project.add_maintainer(user)
  end

  before do
    sign_in(user)
  end

  shared_examples 'executes Amazon Q command' do |action, command|
    it 'calls the AmazonQTriggerService and CreateNoteService' do
      trigger_service = instance_double(Ai::AmazonQ::AmazonQTriggerService)
      expect(Ai::AmazonQ::AmazonQTriggerService).to receive(:new).with(
        user: user,
        command: command,
        source: merge_request,
        note: note,
        input: "",
        discussion_id: note.discussion_id
      ).and_return(trigger_service)
      expect(trigger_service).to receive(:execute)

      create_note_service = instance_double(Ai::AmazonQ::CreateNoteService)
      expect(Ai::AmazonQ::CreateNoteService).to receive(:new).with(
        author: Ai::Setting.instance.amazon_q_service_account_user,
        note: note,
        source: merge_request,
        command: command
      ).and_return(create_note_service)
      expect(create_note_service).to receive(:execute)

      send(action)
    end

    it 'returns a successful response' do
      allow_next_instance_of(Ai::AmazonQ::AmazonQTriggerService) do |service|
        allow(service).to receive(:execute)
      end
      allow_next_instance_of(Ai::AmazonQ::CreateNoteService) do |service|
        allow(service).to receive(:execute)
      end

      send(action)

      expect(response).to have_gitlab_http_status(:success)
    end
  end

  describe 'POST #create' do
    subject(:make_request) do
      post amazon_q_create_path, params: { note_id: note.id, command: 'custom_command' }
    end

    it_behaves_like 'executes Amazon Q command', :make_request, 'custom_command'
  end

  describe 'POST #fix' do
    subject(:make_request) do
      post amazon_q_fix_path, params: { note_id: note.id }
    end

    it_behaves_like 'executes Amazon Q command', :make_request, 'fix'
  end
end
