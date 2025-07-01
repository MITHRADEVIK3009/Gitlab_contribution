# frozen_string_literal: true

module GitlabSubscriptions
  module SelfManaged
    module Trials
      DUO_WITH_AMAZON_Q = 'duo_with_amazon_q'
      ULTIMATE_WITH_DUO_ENTERPRISE = 'ultimate_with_gitlab_duo_enterprise'
      
      TRIAL_TYPES = [
        ULTIMATE_WITH_DUO_ENTERPRISE,
        DUO_WITH_AMAZON_Q
      ].freeze
      
      def self.valid_trial_type?(trial_type)
        TRIAL_TYPES.include?(trial_type)
      end
    end
  end
end
