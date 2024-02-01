# frozen_string_literal: true

class DependencyProxy::Manifest < ApplicationRecord
  include FileStoreMounter
  include TtlExpirable
  include Packages::Destructible
  include EachBatch
  include UpdateNamespaceStatistics

  belongs_to :group
  alias_attribute :namespace, :group

  MAX_FILE_SIZE = 10.megabytes.freeze
  DIGEST_HEADER = 'Docker-Content-Digest'
  ACCEPTED_TYPES = [
    ContainerRegistry::BaseClient::DOCKER_DISTRIBUTION_MANIFEST_V2_TYPE,
    ContainerRegistry::BaseClient::OCI_MANIFEST_V1_TYPE,
    ContainerRegistry::BaseClient::OCI_DISTRIBUTION_INDEX_TYPE,
    ContainerRegistry::BaseClient::DOCKER_DISTRIBUTION_MANIFEST_LIST_V2_TYPE
  ].freeze

  validates :group, presence: true
  validates :file, presence: true
  validates :file_name, presence: true
  validates :digest, presence: true

  scope :order_id_desc, -> { order(id: :desc) }
  scope :with_files_stored_locally, -> { where(file_store: ::DependencyProxy::FileUploader::Store::LOCAL) }
  scope :filter_by_name, -> (name) { where("split_part(file_name, ':', 1) LIKE :name", name: "%#{name}%") }

  scope :order_name, -> (direction) {
    expression = Arel.sql("split_part(file_name, ':', 1)")
    keyset_order = Gitlab::Pagination::Keyset::Order.build([
      Gitlab::Pagination::Keyset::ColumnOrderDefinition.new(
        attribute_name: 'file_name',
        order_expression: direction == :asc ? expression.asc : expression.desc
      )
    ])

    order(keyset_order)
  }

  scope :order_created, -> (direction) { order(created_at: direction) }
  scope :order_version, -> (direction) {
    expression = Arel.sql("split_part(file_name, ':', 2)")
    keyset_order = Gitlab::Pagination::Keyset::Order.build([
      Gitlab::Pagination::Keyset::ColumnOrderDefinition.new(
        attribute_name: 'file_name',
        order_expression: direction == :asc ? expression.asc : expression.desc
      )
    ])

    order(keyset_order)
  }

  mount_file_store_uploader DependencyProxy::FileUploader
  update_namespace_statistics namespace_statistics_name: :dependency_proxy_size

  def self.find_by_file_name_or_digest(file_name:, digest:)
    find_by(file_name: file_name) || find_by(digest: digest)
  end

  def self.order_by(method)
    case method
      when :name_asc then order_name(:asc)
      when :name_desc then order_name(:desc)
      when :created_asc then order_created(:asc)
      when :created_desc then order_created(:desc)
      when :version_asc then order_version(:asc)
      when :version_desc then order_version(:desc)
      else
        order_id_desc
    end
  end
end

DependencyProxy::Manifest.prepend_mod_with('DependencyProxy::Manifest')
