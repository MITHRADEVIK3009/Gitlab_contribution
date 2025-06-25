# frozen_string_literal: true

module GitlabSubscriptions
  module AddOnPurchases
    module SelfManaged
      class BroadcastMessageCronWorker
        include ApplicationWorker

        data_consistency :sticky

        # rubocop:disable Scalability/CronWorkerContext -- This worker does not perform work scoped to a context
        include CronjobQueue

        # rubocop:enable Scalability/CronWorkerContext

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
