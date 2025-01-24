# frozen_string_literal: true

module NotificationRecipients # rubocop:disable Gitlab/BoundedContexts -- Existing module structure
  module Builder
    class ServiceAccount < Base
      attr_reader :project, :current_user, :pipeline_status

      def initialize(project, current_user, pipeline_status)
        @project = project
        @current_user = current_user
        @pipeline_status = pipeline_status
      end

      def build!
        notification_by_sources = related_notification_settings_sources(:custom)

        return if notification_by_sources.blank?

        user_ids = NotificationSetting.from_union(notification_by_sources).select(:user_id)
        add_recipients(user_scope.by_ids(user_ids), :custom, nil)
      end

      def target; end

      def custom_action
        @custom_action ||= :"#{pipeline_status}_pipeline_for_service_account"
      end
    end
  end
end
