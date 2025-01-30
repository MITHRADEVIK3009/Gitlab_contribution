# frozen_string_literal: true

module Emails
  module PipelineSchedules
    def pipeline_schedule_owner_unavailable_email(schedule, recipient)
      pipeline_schedule_mail(schedule, recipient)
    end

    private

    def pipeline_schedule_mail(schedule, recipient)
      raise ArgumentError if recipient.is_a?(Array)

      @description = schedule.description

      @merge_request = if pipeline.merge_request?
                         pipeline.merge_request
                       else
                         pipeline.merge_requests_as_head_pipeline.first
                       end

      add_headers

      email_with_layout(
        to: recipient,
        subject: subject(pipeline_subject(status)))
    end

    def add_headers
      add_project_headers
      add_pipeline_headers
    end

    def add_pipeline_headers
      headers['X-GitLab-Pipeline-Id'] = @pipeline.id
      headers['X-GitLab-Pipeline-Ref'] = @pipeline.ref
      headers['X-GitLab-Pipeline-Status'] = @pipeline.status
    end

    def pipeline_subject(status)
      subject = []

      subject << "#{status} pipeline for #{@pipeline.source_ref}"
      subject << @pipeline.short_sha

      subject.join(' | ')
    end
  end
end
