# frozen_string_literal: true

require 'gitlab/email/handler/base_handler'

# handles issue creation emails with these formats:
#   incoming+gitlab-org-gitlab-ce-20-Author_Token12345678-issue@incoming.gitlab.com
#   incoming+gitlab-org/gitlab-ce+Author_Token12345678@incoming.gitlab.com (legacy)
module Gitlab
  module Email
    module Handler
      class CreateWorkItemHandler < BaseHandler
        include ReplyProcessing

        HANDLER_WORK_ITEM_BASE_REGEX = /(?<namespace_slug>.+)-(?<namespace_id>\d+)/
        HANDLER_REGEX = /\A#{HANDLER_WORK_ITEM_BASE_REGEX}-(?<incoming_email_token>.+)-work-item\z/
        attr_reader :namespace_slug, :namespace_id, :incoming_email_token

        def initialize(mail, mail_key)
          super
          matched = HANDLER_REGEX.match(mail_key.to_s)
          return unless !mail_key&.include?('/') && matched

          @namespace_slug         = matched[:namespace_slug]
          @namespace_id           = matched[:namespace_id]&.to_i
          @incoming_email_token = matched[:incoming_email_token]
        end

        def can_handle?
          incoming_email_token && namespace_id
        end

        def execute
          raise NamespaceNotFound unless namespace

          validate_permission!(:create_work_item)

          result = create_work_item
          work_item = result[:work_item]

          # issue won't be present only on unrecoverable errors
          raise InvalidWorkItemError, result.errors.join(', ') if result.error? && work_item.blank?

          verify_record!(
            record: work_item,
            invalid_exception: InvalidWorkItemError,
            record_name: 'work_item')
        end

        def author
          @author ||= User.find_by_incoming_email_token(incoming_email_token)
        end

        def metrics_event
          :receive_email_create_work_item
        end

        def namespace
          return @namespace if instance_variable_defined?(:@namespace)

          if namespace_id
            @namespace = Namespace.find_by_id(namespace_id)
            @namespace = nil unless valid_namespace_slug?(@namespace)
          end

          @namespace
        end

        private

        def create_work_item
          ::WorkItems::CreateService.new(
            container: namespace,
            current_user: author,
            params: {
              title: mail.subject,
              description: message_including_reply_or_only_quotes
            }
          ).execute
        end

        def valid_namespace_slug?(found_namespace)
          return false unless found_namespace

          namespace_slug == found_namespace.full_path
        end
      end
    end
  end
end
