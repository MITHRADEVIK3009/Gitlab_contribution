# frozen_string_literal: true

module Achievements
  class UserAchievement < ApplicationRecord
    KEYSET_ORDER_BY_ORDER = Gitlab::Pagination::Keyset::Order.build([
      Gitlab::Pagination::Keyset::ColumnOrderDefinition.new(
        attribute_name: 'order',
        order_expression: ::Achievements::UserAchievement.arel_table[:order].asc,
        nullable: :not_nullable,
        distinct: false
      )
    ])

    belongs_to :achievement, inverse_of: :user_achievements, optional: false
    belongs_to :user, inverse_of: :user_achievements, optional: false

    belongs_to :awarded_by_user,
      class_name: 'User',
      inverse_of: :awarded_user_achievements,
      optional: false
    belongs_to :revoked_by_user,
      class_name: 'User',
      inverse_of: :revoked_user_achievements,
      optional: true

    scope :not_revoked, -> { where(revoked_by_user_id: nil) }
    scope :order_by_order_asc, -> { reorder(KEYSET_ORDER_BY_ORDER) }
    scope :order_by_order_desc, -> { order(order: :desc) }
    scope :order_by_id_asc, -> { order(id: :asc) }

    def revoked?
      revoked_by_user_id.present?
    end
  end
end
