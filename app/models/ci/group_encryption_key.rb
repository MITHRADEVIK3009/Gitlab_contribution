# frozen_string_literal: true

module Ci
  class GroupEncryptionKey < Ci::ApplicationRecord
    belongs_to :group, class_name: "::Group", inverse_of: :group_encryption_keys

    has_many :variables, class_name: 'Ci::Variable'
    has_many :group_variables, class_name: 'Ci::GroupVariable'
    has_many :job_variables, class_name: 'Ci::JobVariable'
    has_many :pipeline_variables, class_name: 'Ci::PipelineVariable'
    has_many :pipeline_schedule_variables, class_name: 'Ci::PipelineScheduleVariable'

    attr_encrypted :secret,
      mode: :per_attribute_iv,
      key: Settings.attr_encrypted_db_key_base_32,
      algorithm: 'aes-256-gcm',
      insecure_mode: false,
      encode: false,
      encode_iv: false

    validates :secret, length: { minimum: 32, allow_blank: true }
    validate :ensure_root_group, on: :create

    after_create_commit :enqueue_rotate_encryption_keys_job

    def used?
      variables.exists? ||
        group_variables.exists? ||
        job_variables.exists? ||
        pipeline_variables.exists? ||
        pipeline_schedule_variables.exists?
    end

    private

    def ensure_root_group
      errors.add(:group, :invalid) if group.subgroup?
    end

    def enqueue_rotate_encryption_keys_job
      Ci::RotateGroupEncryptionKeysWorker.perform_async(group_id)
    end
  end
end
