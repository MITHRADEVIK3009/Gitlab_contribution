# frozen_string_literal: true

module EE
  module Types
    module WorkItems
      module WidgetInterface
        extend ActiveSupport::Concern

        class_methods do
          extend ::Gitlab::Utils::Override

          override :all_orphan_types
          def all_orphan_types
            super + EE_ORPHAN_TYPES
          end
        end

        prepended do
          EE_ORPHAN_TYPES = [
            ::Types::WorkItems::Widgets::WeightType,
            ::Types::WorkItems::Widgets::StatusType,
            ::Types::WorkItems::Widgets::IterationType,
            ::Types::WorkItems::Widgets::HealthStatusType,
            ::Types::WorkItems::Widgets::ProgressType,
            ::Types::WorkItems::Widgets::RequirementLegacyType,
            ::Types::WorkItems::Widgets::TestReportsType,
            ::Types::WorkItems::Widgets::ColorType,
            ::Types::WorkItems::Widgets::RolledupDatesType
          ].freeze

          orphan_types(*all_orphan_types)
        end
      end
    end
  end
end
