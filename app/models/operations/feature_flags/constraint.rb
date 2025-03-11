# frozen_string_literal: true

module Operations
  module FeatureFlags
    class Constraint < ApplicationRecord
      ARRAY_OPERATORS = %w[IN NOT_IN].freeze
      NUMERIC_OPERATORS = %w[NUM_EQ NUM_GT NUM_GTE NUM_LT NUM_LTE].freeze
      DATE_OPERATORS = %w[DATE_AFTER DATE BEFORE].freeze
      STRING_OPERATORS = %w[STR_CONTAINS STR_ENDS_WITH STR_STARTS_WITH].freeze
      ALL_OPERATORS = [*ARRAY_OPERATORS, *NUMERIC_OPERATORS, *DATE_OPERATORS, *STRING_OPERATORS].freeze

      self.table_name = 'operations_strategy_constraints'

      belongs_to :strategy, class_name: 'Operations::FeatureFlags::Strategy'

      validates :context_name, presence: true, length: { maximum: 255 }
      validates :operator, presence: true, inclusion: { in: ALL_OPERATORS }
      validates :value, presence: true, length: { maximum: 255 }
      validate :operator_validations

      def operator_validations
        unless (ARRAY_OPERATORS.include?(value) && value.is_a?(Array)) ||
            (NUMERIC_OPERATORS.include?(value) && value.is_a?(Numeric)) ||
            (DATE_OPERATORS.include?(value) && value.is_a?(String)) ||
            (STRING_OPERATORS.include?(value) && value.is_a?(String))
          errors.add(:value, s_('Validation|Invalid value type for operator'))
        end
      end
    end
  end
end
