# frozen_string_literal: true

module Ci
  module HasGroupEncryptionKey
    extend ActiveSupport::Concern

    included do
      belongs_to :group_encryption_key, class_name: 'Ci::GroupEncryptionKey', optional: true
    end
  end
end
