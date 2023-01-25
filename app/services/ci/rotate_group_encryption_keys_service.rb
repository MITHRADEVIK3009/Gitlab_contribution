# frozen_string_literal: true

module Ci
  class RotateGroupEncryptionKeysService < BaseRotateEncryptionKeysService
    self.variable_classes = [
      Ci::Variable,
      Ci::GroupVariable,
      Ci::JobVariable,
      Ci::PipelineVariable,
      Ci::PipelineScheduleVariable
    ].freeze

    attr_reader :group

    def initialize(group)
      @group = group
    end

    def execute
      super

      clean_up_old_keys
      clean_up_subgroup_keys
    end

    private

    def descendant_variables(klass)
      klass.for_group_and_descendants(group)
    end

    def clean_up_old_keys
      latest_key = root_group&.latest_encryption_key
      return unless latest_key

      root_group.group_encryption_keys.each do |key|
        key.destroy if key.created_at < latest_key.created_at && !key.used?
      end
    end

    def clean_up_subgroup_keys
      return unless group.subgroup?

      group.group_encryption_keys.each do |key|
        key.destroy unless key.used?
      end
    end
  end
end
