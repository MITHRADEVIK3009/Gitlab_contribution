# frozen_string_literal: true

module Geo
  class MergeRequestDiffReplicator < Gitlab::Geo::Replicator
    include ::Geo::BlobReplicatorStrategy

    def self.model
      ::MergeRequestDiff
    end

    def carrierwave_uploader
      model_record.external_diff
    end

    # Only for DR
    def self.enabled?
      Gitlab.config.geo.dr || Gitlab::Geo.primary?
    end

    override :consume_event_created
    def consume_event_created(**_params)
      return unless ::Gitlab.config.geo.dr && in_replicables_for_current_secondary?

      download
    end

    override :consume_event_checksum_succeeded
    def consume_event_checksum_succeeded(**_params)
      return unless Gitlab::Geo.secondary?
      return unless ::Gitlab.config.geo.dr
      return unless registry.persisted?

      registry.verification_pending!
    end

    private

    # Only external diffs can be checksummed
    override :checksummable?
    def checksummable?
      model_record.stored_externally? && super
    end
  end
end
