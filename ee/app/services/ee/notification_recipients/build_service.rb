# frozen_string_literal: true

#
# Used by NotificationService to determine who should receive notification
#
module EE
  module NotificationRecipients
    module BuildService
      def self.build_service_account_recipients(...)
        ::NotificationRecipients::Builder::ServiceAccount.new(...).build!.map(&:user)
      end
    end
  end
end