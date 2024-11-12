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
        p = Ci::BuildPrerequisiteState.create!(
          build_id: build.id,
          build: build,
          project_id: build.project_id,
          prereq_type: prereq.name,
          partition_id: build.partition_id
        )
        Ci::BuildPrerequisiteWorker.perform_async(p.id)
      end
    end

    private

    def prerequisites
      build.prerequisites
    end
  end
end
