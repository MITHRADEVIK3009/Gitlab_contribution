# frozen_string_literal: true

module Vulnerabilities
  class BulkConfirmedEvent < Gitlab::EventStore::Event
    def schema
      {
        'type' => 'object',
        'properties' => {
          'vulnerabilities' => {
            type: 'array',
            'items' => {
              'type' => 'object',
              'properties' => {
                'vulnerability_id' => { 'type' => 'integer' },
                'project_id' => { 'type' => 'integer' },
                'namespace_id' => { 'type' => 'integer' },
                'comment' => { 'type' => %w[string null] },
                'user_id' => { 'type' => 'integer' }
              }
            }
          }
        }
      }
    end
  end
end
