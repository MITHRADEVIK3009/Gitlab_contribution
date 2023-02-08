# frozen_string_literal: true

module API
  module Entities
    class Upload < Grape::Entity
      expose :path
    end
  end
end

