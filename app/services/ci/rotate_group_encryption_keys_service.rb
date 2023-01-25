# frozen_string_literal: true

module Ci
  class RotateGroupEncryptionKeysService < BaseGroupService
    BATCH_SIZE = 100

    def execute
      update_variable_keys
      clean_up_old_keys
      clean_up_subgroup_keys
    end

    private

    def update_variable_keys
      variable_classes.each do |klass|
        update_variable_encryption_keys(klass)
      end
    end

    # All classes that use a group_encryption_key
    def variable_classes
      [
        Ci::Variable,
        Ci::GroupVariable,
        Ci::JobVariable,
        Ci::PipelineVariable,
        Ci::PipelineScheduleVariable
      ]
    end

    def update_variable_encryption_keys(klass)
      encryption_key = root_group.latest_encryption_key
      batched(variables_with_old_keys(klass, encryption_key)) do |variable|
        variable.group_encryption_key = encryption_key
        variable.save(validate: false)
      end
    end

    def batched(query, &block)
      query.each_batch(of: BATCH_SIZE) do |relation|
        relation.transaction do
          relation.lock_with_subquery.with_group_encryption_key.each(&block)
        end
      end
    end

    def variables_with_old_keys(klass, encryption_key)
      klass
        .for_group_and_descendants(group)
        .with_previous_group_encryption_keys(encryption_key)
    end

    def clean_up_old_keys
      latest_key = root_group.latest_encryption_key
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

    def root_group
      @root_group ||= group.root_ancestor
    end
  end
end
