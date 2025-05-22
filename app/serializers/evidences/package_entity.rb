# frozen_string_literal: true

module Evidences
  class PackageEntity < Grape::Entity
    expose :id
    expose :name
    expose :version
    expose :package_type
    expose :created_at
    expose :url do |package|
      Gitlab::Routing.url_helpers.project_package_url(package.project, package)
    end

    # Get tags from the package's tag_names method
    expose :tags, &:tag_names

    # Include package files information
    expose :files do |package|
      package.installable_package_files.map do |file|
        {
          id: file.id,
          file_name: file.file_name,
          size: file.size,
          download_path: file_download_path(file)
        }
      end
    end

    private

    def file_download_path(file)
      file.download_path
    rescue StandardError
      nil
    end
  end
end
