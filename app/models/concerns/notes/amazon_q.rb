# frozen_string_literal: true

module Notes
  module AmazonQ
    extend ActiveSupport::Concern

    TIMEOUT_THRESHOLD_END   = 10.minutes.ago
    TIMEOUT_THRESHOLD_START = 1.minute.ago

    included do
      scope :not_done, -> { where("note_html LIKE (?)", "%sent % request to Amazon Q%") }
      scope :recent, -> {
        where('created_at < ? and created_at > ?', TIMEOUT_THRESHOLD_START, TIMEOUT_THRESHOLD_END)
      }
      scope :pending_response_from_q, -> { recent.not_done }
    end
  end
end
