# frozen_string_literal: true

class JobAnnotationEntity < Grape::Entity
  include RequestAwareEntity

  expose :name
  expose :data
end
