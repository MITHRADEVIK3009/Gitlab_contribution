# frozen_string_literal: true

module Ci
  module HasGroupEncryptionKey
    extend ActiveSupport::Concern

    included do
      belongs_to :group_encryption_key, class_name: 'Ci::GroupEncryptionKey', optional: true

      before_create :init_group_encryption_key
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
