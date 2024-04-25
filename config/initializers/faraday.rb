# frozen_string_literal: true

::Faraday::Request.register_middleware(gitlab_error_callback: -> { ::Gitlab::Faraday::ErrorCallback })
::Faraday::Request.register_middleware(client_error_logger: -> { ::Gitlab::Faraday::ClientErrorLogger })
