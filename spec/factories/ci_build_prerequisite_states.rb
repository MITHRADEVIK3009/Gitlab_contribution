# frozen_string_literal: true

FactoryBot.define do
  factory :ci_build_prerequisite_state, class: 'BuildPrerequisiteState' do
    build { association :build }
    state
    message
    project_id { build.project_id }
  end
end
