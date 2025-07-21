# frozen_string_literal: true

FactoryBot.define do
  factory :p_ci_build_prerequisite_states, class: 'BuildPrerequisiteState' do
    build { association :build }
    state
    message
    project_id { build.project_id }
  end
end
