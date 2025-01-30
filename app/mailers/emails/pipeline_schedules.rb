# frozen_string_literal: true

module Emails
  module PipelineSchedules
    def pipeline_schedule_owner_unavailable_email(schedule, recipient)
      raise ArgumentError if recipient.is_a?(Array)

      @description = schedule.description

      email_with_layout(
        to: recipient.notification_email_or_default,
        subject: subject(assign_new_owner_subject(@description)))
    end

    private

    def assign_new_owner_subject(description)
      "Assign a new owner to the pipeline schedule: #{description}"
    end
  end
end
