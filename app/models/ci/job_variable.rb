# frozen_string_literal: true

module Ci
  class JobVariable < Ci::ApplicationRecord
    include Ci::Partitionable
    include Ci::NewHasVariable
    include Ci::RawVariable
    include Ci::HasGroupEncryptionKey
    include BulkInsertSafe

    belongs_to :job, class_name: "Ci::Build", foreign_key: :job_id

    partitionable scope: :job

    alias_attribute :secret_value, :value

    validates :key, uniqueness: { scope: :job_id }, unless: :dotenv_source?

    enum source: { internal: 0, dotenv: 1 }, _suffix: true

    scope :for_projects, ->(project_ids) { joins(:job).where(ci_builds: { project_id: project_ids }) }
    scope :for_group_and_descendants, ->(group) { for_projects(group.all_projects.pluck(:id)) }

    def group
      job.project.group
    end

    private

    def encryption_key
      # Ci::NewHasVariable uses aes-256-gcm, which requires passing in the
      # exact required length for OpenSSL keys.
      # Also see comment in Settings.attr_encrypted_db_key_base_32
      Gitlab::Utils.ensure_utf8_size(super, bytes: 32.bytes)
    end
  end
end
