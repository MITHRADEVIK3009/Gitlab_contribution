# frozen_string_literal: true

module Ci
  class RotateProjectEncryptionKeysService < BaseRotateEncryptionKeysService
    self.variable_classes = [
      Ci::Variable,
      Ci::JobVariable,
      Ci::PipelineVariable,
      Ci::PipelineScheduleVariable
    ].freeze

    attr_reader :project

    def initialize(project)
      @project = project
    end

    private

    def descendant_variables(klass)
      klass.for_projects(project.id)
    end

    def group
      project.group
    end
  end
end
