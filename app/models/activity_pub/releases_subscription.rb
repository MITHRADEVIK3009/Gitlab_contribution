# frozen_string_literal: true

module ActivityPub
  class ReleasesSubscription < ApplicationRecord
    belongs_to :project, optional: false

    enum :status, [:requested, :accepted], default: :requested

    scope :with_shared_inbox, -> { where.not(shared_inbox_url: nil) }
    scope :without_shared_inbox, -> { where(shared_inbox_url: nil) }
    scope :pending_notification, ->(release) do
      where(project_id: release.project_id).where("updated_at < ?", release.released_at)
    end
    scope :with_limit, ->(maximum) { limit(maximum) }
    scope :group_by_shared_inbox, -> { select(:shared_inbox_url).group(:shared_inbox_url) }

    attribute :payload, Gitlab::Database::Type::JsonPgSafe.new

    validates :payload, json_schema: { filename: 'activity_pub_follow_payload' }, allow_blank: true
    validates :subscriber_url, presence: true, uniqueness: { case_sensitive: false, scope: :project_id },
      public_url: true
    validates :subscriber_inbox_url, uniqueness: { case_sensitive: false, scope: :project_id, allow_nil: true },
      public_url: { allow_nil: true }
    validates :shared_inbox_url, public_url: { allow_nil: true }

    class << self
      def find_by_project_and_subscriber(project_id, subscriber_url)
        find_by('project_id = :project_id AND LOWER(subscriber_url) = :subscriber_url',
          project_id: project_id, subscriber_url: subscriber_url.downcase)
      end

      def touch_shared_inbox(project_id, shared_inbox_url)
        where(project_id: project_id, shared_inbox_url: shared_inbox_url).touch_all
      end
    end
  end
end
