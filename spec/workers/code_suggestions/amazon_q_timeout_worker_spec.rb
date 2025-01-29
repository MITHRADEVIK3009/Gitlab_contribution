# frozen_string_literal: true

require 'spec_helper'

RSpec.describe CodeSuggestions::AmazonQTimeoutWorker, feature_category: :code_suggestions do
  let_it_be(:project) { create(:project) }
  let_it_be(:issue) { create(:issue, project: project) }

  let_it_be(:service_account) do
    create(:service_account,
      username: 'test_user',
      email: 'test@example.com',
      name: 'Test User',
      password: "password321!",
      password_confirmation: "password321!",
      organization: Organizations::Organization.first,
      skip_confirmation: true
    )
  end

  let_it_be(:note_with_q_request) do
    create(:note,
      project: project,
      noteable: issue,
      author: service_account,
      note: 'sent code review request to Amazon Q',
      created_at: 5.minutes.ago)
  end

  before do
    allow(Ai::AmazonQ).to receive(:enabled?).and_return(true)
    setting_instance = instance_double(Ai::Setting)
    allow(Ai::Setting).to receive(:instance).and_return(setting_instance)
    allow(setting_instance).to receive(:amazon_q_service_account_user).and_return(service_account)
  end

  describe '#perform' do
    subject(:perform_worker) { described_class.new.perform }

    context 'with pending Q requests' do
      it 'creates timeout responses' do
        expect { perform_worker }.to change { Note.count }.by(1)

        last_note = Note.last
        expect(last_note.noteable).to eq(issue)
        expect(last_note.project).to eq(project)
        expect(last_note.note).to include(I18n.t(:"errors.messages.amazon_q_timeout"))
        expect(last_note.system).to be false
      end

      context 'when there are newer notes' do
        before do
          create(:note,
            project: project,
            noteable: issue,
            author: service_account,
            note: 'A newer comment',
            created_at: 1.minute.ago)
        end

        it 'does not create timeout responses' do
          expect { perform_worker }.not_to change { Note.count }
        end
      end

      context 'when the request is too old' do
        before do
          note_with_q_request.update!(created_at: 15.minutes.ago)
        end

        it 'does not create timeout responses' do
          expect { perform_worker }.not_to change { Note.count }
        end
      end

      context 'when the request is too recent' do
        before do
          note_with_q_request.update!(created_at: 30.seconds.ago)
        end

        it 'does not create timeout responses' do
          expect { perform_worker }.not_to change { Note.count }
        end
      end
    end

    context 'without pending Q requests' do
      before do
        note_with_q_request.destroy!
      end

      it 'does not create any notes' do
        expect { perform_worker }.not_to change { Note.count }
      end
    end
  end

  describe 'worker configuration' do
    it 'is set as non-retryable' do
      expect(described_class.sidekiq_options['retry']).to be true
    end

    it 'is idempotent' do
      expect(described_class).to be_idempotent
    end
  end
end
