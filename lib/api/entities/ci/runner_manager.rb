# frozen_string_literal: true

module API
  module Entities
    module Ci
      class RunnerManager < Grape::Entity
        expose :id, documentation: { type: 'integer', example: 8 }
        expose :created_at, documentation: { type: 'string', example: '2023-10-24T01:27:06.549Z' }
        expose :contacted_at, documentation: { type: 'string', example: '2023-10-24T01:27:06.549Z' }
        expose :system_xid, documentation: { type: 'string', example: 's_659f7ad8c353' }
        expose :version, documentation: { type: 'string', example: '1.2.3' }
        expose :revision, documentation: { type: 'string', example: 'd89a789a' }
        expose :platform, documentation: { type: 'string', example: 'darwin' }
        expose :architecture, documentation: { type: 'string', example: 'arm64' }
        expose :ip_address, documentation: { type: 'string', example: '127.0.0.1' }
        expose :status, documentation: { type: 'string', example: 'online' }
        expose :runner, documentation: {
          type: 'object',
          example: '{{"id":31,"description":"","ip_address":"127.0.0.1","active":true,"paused":false,' \
                   '"is_shared":false,"runner_type":"project_type","name":null,"online":true,"status":"online"}}'
        }
        expose :config, documentation: { type: 'object', example: '{"filename":"ci_runner_config"}' }
      end
    end
  end
end
