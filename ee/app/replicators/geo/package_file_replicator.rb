# frozen_string_literal: true

module Geo
  class PackageFileReplicator < Gitlab::Geo::Replicator
    include ::Geo::BlobReplicatorStrategy

    def self.model
      ::Packages::PackageFile
    end

    # Only for DR
    def self.enabled?
      Gitlab.config.geo.dr || Gitlab::Geo.primary?
    end

    def carrierwave_uploader
      model_record.file
    end
  end
end
