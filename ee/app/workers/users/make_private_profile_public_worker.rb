# frozen_string_literal: true

module Users
  class MakePrivateProfilePublicWorker
    include ApplicationWorker

    feature_category :user_profile

    idempotent!

    data_consistency :always # rubocop:disable SidekiqLoadBalancing/WorkerDataConsistency

    urgency :high

    def perform(current_user_id)
      current_user = User.find(current_user_id)
      return unless current_user

      return unless current_user.can_admin_all_resources?

      User.with_private_profile.each_batch do |users|
        users.each do |user|
          params = { user: user, private_profile: false }
          Users::UpdateService.new(current_user, params).execute
        end
      end
    end
  end
end
