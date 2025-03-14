# frozen_string_literal: true

module WorkItems
  class BulkNotesCreateWorker
    include ApplicationWorker

    ALLOWED_NOTEABLE_TYPES = %w[issue].freeze

    data_consistency :sticky

    sidekiq_options retry: 3

    idempotent!

    def perform(user_id, project_id, operation_uuid, noteable_type, noteable_ids, notes_params)
      user = User.find_by_id(user_id)
      return unless user

      project = Project.find_by_id(project_id)
      return unless project

      raise "Noteable type #{noteable_type} is not allowed" unless ALLOWED_NOTEABLE_TYPES.include?(noteable_type)

      bulk_operation = init_bulk_operation(operation_uuid, user)
      return if bulk_operation.completed?

      bulk_operation.running! unless bulk_operation.running?

      notes_params = Gitlab::Json.parse(notes_params)

      begin
        noteables = find_noteables(project, noteable_type, noteable_ids)

        noteables.each do |noteable|
          next unless Ability.allowed?(user, :create_note, noteable)
          next if bulk_operation.notes.where(noteable_id: noteable.id).exists? # rubocop: disable CodeReuse/ActiveRecord -- straightforward usage

          note = Notes::CreateService.new(
            project,
            user,
            notes_params.to_h.merge(
              noteable_type: noteable_type,
              noteable_id: noteable.id
            ).symbolize_keys
          ).execute

          (bulk_operation.notes << note) if note.persisted?
        end

        bulk_operation.completed!
      rescue StandardError => e
        bulk_operation.failed!
        raise e
      end
    end

    private

    def init_bulk_operation(operation_uuid, user)
      @bulk_operation ||= BulkOperation.find_or_create_by!( # rubocop: disable CodeReuse/ActiveRecord -- straightforward usage
        uuid: operation_uuid,
        operation_type: 'create',
        target_resource: 'notes',
        user: user
      )
    end

    def find_noteables(project, noteable_type, noteable_ids)
      case noteable_type
      when 'issue'
        project.issues.where(iid: noteable_ids) # rubocop: disable CodeReuse/ActiveRecord -- straightforward usage
      else
        raise "Unsupported noteable type: #{noteable_type}"
      end
    end
  end
end
