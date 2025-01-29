# frozen_string_literal: true

module CodeSuggestions
  class AmazonQTimeoutWorker
    include ApplicationWorker

    data_consistency :sticky
    sidekiq_options retry: true
    queue_namespace :cronjob
    idempotent!
    feature_category :code_suggestions
    urgency :low

    def perform
      return unless Ai::AmazonQ.enabled?

      Note.pending_response_from_q.each { |note| process_timeout_note(note) }
    end

    private

    def process_timeout_note(note)
      noteable = note.noteable
      return if noteable.notes.any? { |n| n.created_at > note.created_at }

      create_timeout_response(noteable)
    end

    def create_timeout_response(noteable)
      Note.create!(
        noteable: noteable,
        project: noteable.project,
        author: q_service_account_user,
        note: error_message,
        system: false
      )
    end

    def error_message
      I18n.t(:"errors.messages.amazon_q_timeout")
    end

    def q_service_account_user
      Ai::Setting.instance.amazon_q_service_account_user
    end
  end
end
