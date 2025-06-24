# frozen_string_literal: true

module Vulnerabilities
  class BulkConfirmService < BaseBulkUpdateService
    private

    def update(vulnerabilities_ids)
      selected_vulnerabilities = vulnerabilities_to_update(vulnerabilities_ids)
      vulnerability_attrs = vulnerabilities_attributes(selected_vulnerabilities)
      return if vulnerability_attrs.empty?

      db_attributes = db_attributes_for(vulnerability_attrs)

      SecApplicationRecord.transaction do
        update_support_tables(selected_vulnerabilities, db_attributes)
        Vulnerabilities::BulkEsOperationService.new(selected_vulnerabilities).execute do |vulnerabilities|
          vulnerabilities.update_all(db_attributes[:vulnerabilities])
        end
      end

      attrs = vulnerability_attrs.map do |id, _, project_id, namespace_id|
        {
          vulnerability_id: id,
          project_id: project_id,
          namespace_id: namespace_id,
          comment: comment,
          user_id: user.id
        }
      end

      Gitlab::EventStore.publish(::Vulnerabilities::BulkConfirmedEvent.new(data: { vulnerabilities: attrs }))
    end

    def vulnerabilities_to_update(ids)
      Vulnerability.id_in(ids).with_projects
    end

    def update_support_tables(vulnerabilities, db_attributes)
      Vulnerabilities::StateTransition.insert_all!(db_attributes[:state_transitions])

      Vulnerabilities::Read
        .by_vulnerabilities(vulnerabilities)
        .update_all(auto_resolved: false)
    end

    def vulnerabilities_attributes(vulnerabilities)
      vulnerabilities
        .select(:id, :state, :project_id).with_projects
        .map { |v| [v.id, v.state, v.project_id, v.project.project_namespace_id] }
    end

    def db_attributes_for(vulnerability_attrs)
      {
        vulnerabilities: vulnerabilities_update_attributes,
        system_notes: system_note_attributes_for(vulnerability_attrs),
        state_transitions: transition_attributes_for(vulnerability_attrs)
      }
    end

    def vulnerabilities_update_attributes
      {
        state: :confirmed,
        auto_resolved: false,
        confirmed_by_id: user.id,
        confirmed_at: now,
        updated_at: now,
        dismissed_at: nil,
        dismissed_by_id: nil,
        resolved_at: nil,
        resolved_by_id: nil
      }
    end

    def transition_attributes_for(vulnerability_attrs)
      vulnerability_attrs.map do |id, from_state, project_id, _namespace_id|
        {
          vulnerability_id: id,
          from_state: from_state,
          to_state: :confirmed,
          comment: comment,
          author_id: user.id,
          project_id: project_id,
          created_at: now,
          updated_at: now
        }
      end
    end

    def system_note_attributes_for(vulnerability_attrs)
      vulnerability_attrs.map do |id, _, project_id, namespace_id|
        {
          noteable_type: "Vulnerability",
          noteable_id: id,
          project_id: project_id,
          namespace_id: namespace_id,
          system: true,
          note: ::SystemNotes::VulnerabilitiesService.formatted_note(
            'changed',
            :confirmed,
            nil,
            comment
          ),
          author_id: user.id,
          created_at: now,
          updated_at: now,
          discussion_id: Discussion.discussion_id(Note.new({
            noteable_id: id,
            noteable_type: "Vulnerability"
          }))
        }
      end
    end

    def system_note_metadata_attributes_for(results)
      results.map do |row|
        id = row['id']
        {
          note_id: id,
          action: system_note_metadata_action,
          created_at: now,
          updated_at: now
        }
      end
    end

    def system_note_metadata_action
      'vulnerability_confirmed'
    end
  end
end
