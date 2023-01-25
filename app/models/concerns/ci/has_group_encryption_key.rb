# frozen_string_literal: true

module Ci
  module HasGroupEncryptionKey
    extend ActiveSupport::Concern

    include EachBatch

    included do
      belongs_to :group_encryption_key, class_name: 'Ci::GroupEncryptionKey', optional: true

      before_create :init_group_encryption_key

      scope :with_group_encryption_key, -> { includes(:group_encryption_key) }
      scope :with_previous_group_encryption_keys, ->(group_encryption_key) do
        if group_encryption_key
          left_joins(:group_encryption_key)
            .where('ci_group_encryption_keys.id IS NULL OR ci_group_encryption_keys.created_at < ?',
              group_encryption_key.created_at)
        else
          where.not(group_encryption_key_id: nil)
        end
      end

      # Prevent "FOR UPDATE cannot be applied to the nullable side of an outer join"
      scope :lock_with_subquery, -> { unscoped.where(id: select(:id)).lock }
    end

    def group_encryption_key=(key)
      plain_value = value
      result = super(key)
      self.value = plain_value
      result # rubocop:disable Lint/Void
    end

    private

    def encryption_key
      group_encryption_key&.secret.presence || global_encryption_key
    end

    def global_encryption_key
      Settings.attr_encrypted_db_key_base
    end

    def init_group_encryption_key
      # implement #group in including classes.
      # group is expected not to change anymore after creation
      self.group_encryption_key = group&.root_ancestor&.latest_encryption_key
    end
  end
end
