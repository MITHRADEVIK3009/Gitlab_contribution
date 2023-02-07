# frozen_string_literal: true

module API
  module Entities
    class ProjectUploadList < Grape::Entity
      include Gitlab::Routing

      expose :id, as: :id
      expose :created_at, as: :created_at

      expose :name do |uploader|
        file_name = File.basename(uploader.path)
        file_name
      end

      expose :full_path, as: :path do |uploader|

        protocol = Rails.application.routes.default_url_options[:protocol]
        host = Rails.application.routes.default_url_options[:host]
        url = "#{protocol}://#{host}/api/v4/#{uploader.secret}/#{uploader.path}"
        url

      end
    
    end
  end
end
