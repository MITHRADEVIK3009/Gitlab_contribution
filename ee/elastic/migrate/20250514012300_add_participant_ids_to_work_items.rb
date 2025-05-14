# frozen_string_literal: true

class AddParticipantIdsToWorkItems < Elastic::Migration
  include Search::Elastic::MigrationUpdateMappingsHelper

  DOCUMENT_TYPE = WorkItem

  def new_mappings
    {
      participant_ids: { type: 'integer' }
    }
  end
end
