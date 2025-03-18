# frozen_string_literal: true

class BulkOperationPolicy < BasePolicy # rubocop:disable Gitlab/BoundedContexts, Gitlab/NamespacedClass -- Policy for general purpose class that doesn't belong to any specific bounded context
  condition(:is_author) { @subject.user == @user }

  rule { admin | is_author }.policy do
    enable :read
  end
end
