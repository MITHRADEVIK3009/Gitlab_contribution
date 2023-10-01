# frozen_string_literal: true

module Mutations
  module Ci
    module PipelineTrigger
      class Delete < Base
        graphql_name 'PipelineTriggerDelete'

        def resolve(id:)
          trigger = authorized_find!(id: id)
          response = ::Ci::PipelineTriggers::DestroyService.new(trigger.project, current_user, trigger).execute

          { errors: response.errors }
        end
      end
    end
  end
end
