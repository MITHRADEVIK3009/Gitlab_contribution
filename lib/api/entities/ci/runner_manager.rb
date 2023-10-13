# frozen_string_literal: true

module API
  module Entities
    module Ci
      class RunnerManager < Grape::Entity
        expose :id, documentation: { type: 'integer', example: 8 }
        expose :executor_type, documentation: { type: 'string', example: 'docker' }
        expose :ip_address, documentation: { type: 'string', example: '127.0.0.1' }
        expose :version, documentation: { type: 'string', example: '16.4.0' }
        expose :platform, documentation: { type: 'string', example: 'linux' }
        expose :architecture, documentation: { type: 'string', example: 'arm64' }
        expose :system_xid, documentation: { type: 'string', example: 'r_abc123' }
      end
    end
  end
end
