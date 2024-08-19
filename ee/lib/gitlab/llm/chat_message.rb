# frozen_string_literal: true

module Gitlab
  module Llm
    class ChatMessage < AiMessage
      RESET_MESSAGE = '/reset'
      CLEAR_HISTORY_MESSAGES = %w[/clear].freeze

      def save!
        storage = ChatStorage.new(user, agent_version_id)

        if CLEAR_HISTORY_MESSAGES.include?(content)
          storage.clear!
        else
          storage.add(self)
        end
      end

      def conversation_reset?
        content == RESET_MESSAGE
      end

      def clear_history?
        CLEAR_HISTORY_MESSAGES.include?(content)
      end

      def question?
        user? && !conversation_reset? && !clear_history?
      end

      def chat?
        true
      end
    end
  end
end
