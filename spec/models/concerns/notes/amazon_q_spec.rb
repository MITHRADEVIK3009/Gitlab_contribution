# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Notes::AmazonQ, feature_category: :code_suggestions do
  let_it_be(:project) { create(:project) }
  let_it_be(:user) { create(:user) }
  let_it_be(:issue) { create(:issue, project: project) }

  let_it_be(:note_with_q_request) do
    create(:note,
      project: project,
      noteable: issue,
      author: user,
      note: 'sent code review request to Amazon Q',
      created_at: 5.minutes.ago)
  end

  let_it_be(:note_without_q_request) do
    create(:note,
      project: project,
      noteable: issue,
      author: user,
      note: 'Regular comment',
      created_at: 5.minutes.ago)
  end

  let_it_be(:old_note_with_q_request) do
    create(:note,
      project: project,
      noteable: issue,
      author: user,
      note: 'sent code review request to Amazon Q',
      created_at: 15.minutes.ago)
  end

  let_it_be(:very_recent_note_with_q_request) do
    create(:note,
      project: project,
      noteable: issue,
      author: user,
      note: 'sent code review request to Amazon Q',
      created_at: 30.seconds.ago)
  end

  it 'does not allow STI' do
    expect(described_class).not_to be_a(Class)
  end

  describe '.not_done' do
    let(:collection) { Note.not_done }

    it 'returns notes with Amazon Q requests' do
      expect(collection).to include(note_with_q_request)
      expect(collection).not_to include(note_without_q_request)
    end
  end

  describe '.recent' do
    let(:collection) { Note.recent }

    it 'returns notes created between threshold times' do
      expect(collection).to include(note_with_q_request)
      expect(collection).not_to include(old_note_with_q_request)
      expect(collection).not_to include(very_recent_note_with_q_request)
    end
  end

  describe '.pending_response_from_q' do
    let(:collection) { Note.pending_response_from_q }

    it 'returns recent notes with Amazon Q requests' do
      expect(collection).to include(note_with_q_request)
      expect(collection).not_to include(note_without_q_request)
      expect(collection).not_to include(old_note_with_q_request)
      expect(collection).not_to include(very_recent_note_with_q_request)
    end

    it 'combines recent and not_done scopes' do
      expect(Note).to receive(:recent).and_call_original
      expect(Note).to receive(:not_done).and_call_original

      collection
    end
  end
end
