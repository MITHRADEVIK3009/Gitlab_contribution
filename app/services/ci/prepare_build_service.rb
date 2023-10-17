# frozen_string_literal: true

module Ci
  class PrepareBuildService
    attr_reader :build

    def initialize(build)
      @build = build
    end

    def execute
      # Async execute each prereq
      prerequisites.map do |prereq|
        BuildPrerequisiteWorker.new.perform_async(build.id, prereq.name)
      end
    end

    private

    def prerequisites
      build.prerequisites
    end
  end
end
