# frozen_string_literal: true

class BulkOperationSerializer < BaseSerializer # rubocop:disable Gitlab/NamespacedClass -- This is a serializer for a general purpose class that doesn't belong to any specific bounded context
  entity API::Entities::BulkOperation
end
