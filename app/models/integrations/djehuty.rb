# frozen_string_literal: true

module Integrations
  class Djehuty < Integration
    include HasWebHook

    # DEFAULT_URL = 'https://data.4tu.nl/'
    DEFAULT_URL = 'http://127.0.0.1:3000'
    DEFAULT_ENDPOINT = "/api/v3/webhook"
    with_options if: :activated? do
      validates :url, presence: true
      validates :api_key, presence: true, format: { with: /\A\w+\z/ }
      # validates :url, presence: true, format: { with: (https:\/\/www\.|http:\/\/www\.|https:\/\/|http:\/\/)?[a-zA-Z0-9]{2,}(\.[a-zA-Z0-9]{2,})(\.[a-zA-Z0-9]{2,})? }
    end

    def self.supported_events
      %w[tag_push]
    end

    def self.title
      'Djehuty'
    end

    def self.description
      s_("Integration for 4TU ResearchData")
    end

    def self.to_param
      'djehuty'
    end

    def sections
      [
        {
          type: SECTION_TYPE_CONNECTION,
          title: s_('Integrations|Connection details'),
          description: help
        },
        {
          type: SECTION_TYPE_CONFIGURATION,
          title: _('Configuration'),
          description: s_('Advanced configuration for integration')
        }
      ]
    end

    field :url,
      type: :text,
      title: 'URL',
      help: -> {
              s_('The URL of the 4TU Researchdata webhook endpoint.')
            }, required: true,
      description: -> {
                     s_('The URL of the 4TU Researchdata webhook endpoint.')
                   },
      section: SECTION_TYPE_CONNECTION

    field :api_key,
      type: :text,
      title: "API KEY",
      help: -> {
              s_('The API key of the 4TU Researchdata webhook endpoint.')
            }, required: true,
      description: -> {
                     s_('The API key of the 4TU Researchdata webhook endpoint.')
                   },
      section: SECTION_TYPE_CONNECTION

    # Return the URL to be used for the webhook.
    def hook_url
      url = URI.parse(url)
      url.presence
    end

    # Return the url variables to be used for the webhook.
    def url_variables
      { 'api_key' => api_key }
    end

    def execute(_params)
      Rails.log "exec"
    end
  end
end
