# frozen_string_literal: true

FactoryBot.define do
  factory :note_metadata, class: 'Notes::NoteMetadata' do
    note
    email_participant { 'user@example.com' }
    attributed_author_name { 'Attributed author name' }
    attributed_author_email { 'user@example.com' }
  end
end
