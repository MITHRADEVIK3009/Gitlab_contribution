# frozen_string_literal: true

module Ai
  module AmazonQ
    class Commands
      MERGE_REQUEST_SUBCOMMANDS = %w[dev review review_and_fix test].freeze
      ISSUE_SUBCOMMANDS = %w[dev transform].freeze
    end
  end
end
