# frozen_string_literal: true

module Gitlab
  module Search
    module Elastic
      class Logger < ::Gitlab::JsonLogger
        def self.file_name_noext
          'elasticsearch'
        end
      end
    end
  end
end
