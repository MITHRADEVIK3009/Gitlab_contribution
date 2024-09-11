# frozen_string_literal: true

module Geo
  class DependencyProxyBlobReplicator < Gitlab::Geo::Replicator
    include ::Geo::BlobReplicatorStrategy

    def self.model
      ::DependencyProxy::Blob
    end

    def carrierwave_uploader
      model_record.file
    end

    # Only for DR
    def self.enabled?
      ::Gitlab.config.geo.dr || Gitlab::Geo.primary?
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
    ##
  end
end
