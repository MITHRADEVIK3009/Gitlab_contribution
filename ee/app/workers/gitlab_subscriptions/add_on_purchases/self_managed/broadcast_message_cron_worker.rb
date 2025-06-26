# frozen_string_literal: true

module GitlabSubscriptions
  module AddOnPurchases
    module SelfManaged
      class BroadcastMessageCronWorker
        include ApplicationWorker

        data_consistency :sticky

        # This worker processes all licenses system-wide and is not scoped to a specific context
        # It creates broadcast messages for all users based on license status
        # rubocop: disable Scalability/CronWorkerContext -- No specific context applies as this worker operates on system-wide license data
        include CronjobQueue

        # rubocop: enable Scalability/CronWorkerContext

        feature_category :subscription_management

        idempotent!

        def perform
          License.with_valid_license do |license|
            GitlabSubscriptions::AddOnPurchases::SelfManaged::BroadcastMessageService
              .new(license)
              .execute
          end
        end
      end
    end
  end
end
