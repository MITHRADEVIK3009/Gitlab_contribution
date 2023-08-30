# frozen_string_literal: true

module Integrations
  class AdmissionController < Integrations::HasWebHook
    field :url,
      type: :text,
      title: -> { s_('Admission Controller endpoint') },
      placeholder: 'https://endpoint:port',
      required: true

    field :token,
      type: :password,
      title: -> { s_('Admission Controller endpoint auth token') },
      help: -> do
        s_('ProjectService|The token required to authenticate against the admissiomn controller endpoint')
      end,
      non_empty_password_title: -> { s_('ProjectService|Enter new token') },
      non_empty_password_help: -> { s_('ProjectService|Leave blank to use current token') },
      required: false

    def self.supported_events
      # webhook is not triggered by events, but rather directly invoked
      # as part of a job's preparing phase
      []
    end

    def title
      'Admission Controller'
    end

    def description
      'Control how runners are managed and tagged'
    end

    def execute(id, variables, tags)
      body = { id: id, variables: variables.to_hash, tags: tags }
      # TODO: inject callback url with token here
      Gitlab::HTTP.post(url, body: Gitlab::Json.dump(body), headers: { 'Content-Type' => 'application/json' })
    end
  end
end
