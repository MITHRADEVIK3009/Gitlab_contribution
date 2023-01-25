# frozen_string_literal: true

module Ci
  class BaseRotateEncryptionKeysService
    BATCH_SIZE = 100

    # All classes that use a group_encryption_key
    class_attribute :variable_classes, default: []

    def execute
      variable_classes.each do |klass|
        update_variable_encryption_keys(klass)
      end
    end

    private

    def update_variable_encryption_keys(klass)
      encryption_key = root_group&.latest_encryption_key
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
      descendant_variables(klass).with_previous_group_encryption_keys(encryption_key)
    end

    def descendant_variables(klass)
      klass.none
    end

    def root_group
      @root_group ||= group&.root_ancestor
    end
  end
end
