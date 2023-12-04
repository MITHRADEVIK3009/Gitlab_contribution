# frozen_string_literal: true

module Gitlab
  module OpenPolicyAgent
    Error = Class.new(StandardError)
    DisabledError = Class.new(Error)
    FormatError = Class.new(Error)
    RequestError = Class.new(Error)
    UndefinedError = Class.new(Error)

    def self.enabled?
      Settings.openpolicyagent.enabled
    end

    def self.base_url
      Settings.openpolicyagent.url
    end

    def self.well_formed_data_path?(path)
      %r{^[a-zA-Z_][a-zA-Z0-9_]*(/[a-zA-Z_][a-zA-Z0-9_]*)*$}.match? path
    end

    def self.data(path, input: nil)
      raise FormatError unless well_formed_data_path? path
      raise DisabledError unless enabled?

      resp = Gitlab::HTTP.post("/data/#{path}", body: Gitlab::Json.dump({input: input}), base_uri: base_url, allow_local_requests: true)
      raise RequestError unless resp.success?

      body = Gitlab::Json.parse(resp.body)
      raise UndefinedError unless body.has_key? 'result'

      body['result']
    end
  end
end
