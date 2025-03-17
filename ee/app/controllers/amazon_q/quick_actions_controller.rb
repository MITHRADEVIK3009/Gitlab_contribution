# frozen_string_literal: true

module AmazonQ
  class QuickActionsController < ApplicationController
      def fix
        execute_amazon_q_command(
          command: 'fix',
          note: params[:note]
        )
      end

      private

      def execute_amazon_q_command(command:, note:)
        merge_request = MergeRequest.find(note[:noteable_id])
        note_obj = Note.find(note[:id])

        Ai::AmazonQ::AmazonQTriggerService.new(
          user: current_user,
          command: command,
          source: merge_request,
          note: note_obj,
          input: "",
          discussion_id: note[:discussion_id]
        ).execute
      end

      def permitted_params
        params.permit(:note)
      end
  end
end
