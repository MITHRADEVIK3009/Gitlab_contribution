# frozen_string_literal: true

module Ai
  module AmazonQ
    class << self
      def feature_available?
        return false unless License.feature_available?(:amazon_q)

        service = CloudConnector::AvailableServices.find_by_name(:amazon_q_integration)

        if service.free_access?
          !::GitlabSubscriptions::AddOnPurchase.for_duo_pro_or_duo_enterprise.active.exists?
        else
          ::GitlabSubscriptions::AddOnPurchase.for_duo_amazon_q.active.exists?
        end
      end

      def feature_available_for_project?(project:)
        Rails.cache.fetch(["amazon_q_available", project.id, project.updated_at], expires_in: 1.hour) do
          return false unless enabled?
          return false if application_settings.duo_never_on?

          if project.group
            return false if project.group.self_and_ancestors.any? do |group|
              group.namespace_settings&.duo_availability == :never_on
            end
          end

          return false if project.namespace.namespace_settings.duo_availability == :never_on

          return true if project.project_setting.duo_features_enabled

          if project.group
            return false if project.group.self_and_ancestors.any? do |group|
              group.namespace_settings&.duo_availability == :default_off
            end
          end

          return false if project.namespace.namespace_settings.duo_availability == :default_off

          true
        end
      end

      def connected?
        return false unless feature_available?

        ai_settings.amazon_q_ready
      end

      def enabled?
        feature_available? && connected?
      end

      def should_block_service_account?(availability:)
        availability == "never_on"
      end

      def ensure_service_account_blocked!(current_user:, service_account: nil)
        service_account ||= ai_settings.amazon_q_service_account_user

        return ServiceResponse.success(message: "Service account not found. Nothing to do.") unless service_account

        if service_account.blocked?
          ServiceResponse.success(message: "Service account already blocked. Nothing to do.")
        else
          ServiceResponse.from_legacy_hash(::Users::BlockService.new(current_user).execute(service_account))
        end
      end

      def ensure_service_account_unblocked!(current_user:, service_account: nil)
        service_account ||= ai_settings.amazon_q_service_account_user

        return ServiceResponse.error(message: "Service account not found.") unless service_account

        if service_account.blocked?
          ServiceResponse.from_legacy_hash(::Users::UnblockService.new(current_user).execute(service_account))
        else
          ServiceResponse.success(message: "Service account already unblocked. Nothing to do.")
        end
      end

      private

      def ai_settings
        Ai::Setting.instance
      end

      def application_settings
        ::Gitlab::CurrentSettings.current_application_settings
      end
    end
  end
end
