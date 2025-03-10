# frozen_string_literal: true

module AmazonQ
  class QuickActionsController < ApplicationController
    before_action :set_note_and_merge_request
    before_action :authorize_amazon_q_action

    def create
      execute_amazon_q_command(permitted_params[:command])
    end

    def fix
      execute_amazon_q_command('fix')
    end

    private

    def set_note_and_merge_request
      @note = Note.find(permitted_params[:note_id])
      @merge_request = @note.noteable
    end

    def authorize_amazon_q_action
      return if Ability.allowed?(current_user, :trigger_amazon_q, @merge_request)

      render json: { error: 'Unauthorized' }, status: :unauthorized
    end

    def validate_command(command)
      ::Ai::AmazonQValidateCommandSourceService.new(
        command: command,
        source: @merge_request
      ).validate
    rescue Ai::AmazonQValidateCommandSourceService::UnsupportedCommandError => error
      render json: { error: error.message }, status: :unprocessable_entity
    end

    def execute_amazon_q_command(command)
      validate_command(command)

      Ai::AmazonQ::AmazonQTriggerService.new(
        user: current_user,
        command: command,
        source: @merge_request,
        note: @note,
        input: "",
        discussion_id: @note.discussion_id
      ).execute

      Ai::AmazonQ::CreateNoteService.new(
        author: Ai::Setting.instance.amazon_q_service_account_user,
        note: @note,
        source: @merge_request,
        command: command
      ).execute
    end

    def permitted_params
      params.permit(:note_id, :command)
    end
  end
end
