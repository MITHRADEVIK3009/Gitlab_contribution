# frozen_string_literal: true

require 'spec_helper'
require File.expand_path('ee/elastic/migrate/20250514012300_add_participant_ids_to_work_items.rb')

# See https://docs.gitlab.com/ee/development/testing_guide/best_practices.html#elasticsearch-specs
# for more information on how to write search migration specs for GitLab.
RSpec.describe AddParticipantIdsToWorkItems, feature_category: :global_search do
  let(:version) { 20250514012300 }

  # Pending spec implementation
  it 'is implemented with proper tests' do
    pending 'to be implemented'
  end
end
