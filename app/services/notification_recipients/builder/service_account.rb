# frozen_string_literal: true

module NotificationRecipients
  module Builder
    class ServiceAccount < Base
      attr_reader :project, :current_user

      def initialize(project, current_user)
        @project = project
        @current_user = current_user
      end

      def build!
      end

      def target
      end
    end
  end
end
