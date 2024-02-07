# frozen_string_literal: true

module Integrations
  class DiffblueCover < Integration
    field :diffblue_license_key,
      section: SECTION_TYPE_CONNECTION,
      type: :password,
      title: -> { s_('DiffblueCover|License key') },
      description: -> { s_('DiffblueCover|Diffblue Cover license key.') },
      non_empty_password_title: -> { s_('DiffblueCover|License key') },
      non_empty_password_help: -> {
        format(
          s_(
            'DiffblueCover|Leave blank to use your current license key. ' \
            'New licenses can be obtained from %{diffblue_link_buy}.'
          ),
          diffblue_link_buy: diffblue_link_buy
        )
      },
      exposes_secrets: true,
      required: true,
      is_secret: true,
      placeholder: 'XXXX-XXXX-XXXX-XXXX',
      help: -> {
        format(
          s_(
            'DiffblueCover|Enter your Diffblue Cover license key or ' \
            'go to %{diffblue_link_try} to obtain a free trial license.'
          ),
          diffblue_link_try: diffblue_link_try
        )
      }

    field :diffblue_access_token_name,
      section: SECTION_TYPE_CONFIGURATION,
      title: -> { s_('DiffblueCover|Name') },
      description: -> { s_('DiffblueCover|Access token name used by Diffblue Cover in pipelines.') },
      required: true,
      placeholder: -> { s_('DiffblueCover|My token name') }

    field :diffblue_access_token_secret,
      section: SECTION_TYPE_CONFIGURATION,
      type: :password,
      title: -> { s_('DiffblueCover|Secret') },
      description: -> { s_('DiffblueCover|Access token secret used by Diffblue Cover in pipelines.') },
      non_empty_password_title: -> { s_('DiffblueCover|Secret') },
      non_empty_password_help: -> { s_('DiffblueCover|Leave blank to use your current secret value.') },
      required: true,
      is_secret: true,
      placeholder: 'glpat-XXXXXXXXXXXXXXXXXXXX' # gitleaks:allow

    with_options if: :activated? do
      validates :diffblue_license_key, presence: true
      validates :diffblue_access_token_name, presence: true
      validates :diffblue_access_token_secret, presence: true
    end

    def self.title
      'Diffblue Cover'
    end

    def self.description
      s_('DiffblueCover|Automatically write comprehensive, human-like Java unit tests.')
    end

    def self.to_param
      'diffblue_cover'
    end

    def self.help
      s_('DiffblueCover|Automatically write comprehensive, human-like Java unit tests.')
    end

    def avatar_url
      ActionController::Base.helpers.image_path('illustrations/third-party-logos/integrations-logos/diffblue.svg')
    end

    def self.supported_events
      []
    end

    def sections
      [
        {
          type: SECTION_TYPE_CONNECTION,
          title: s_('DiffblueCover|Integration details'),
          description:
            s_(
              'DiffblueCover|Diffblue Cover is a generative AI platform that automatically ' \
              'writes comprehensive, human-like Java unit tests. Integrate Diffblue ' \
              'Cover into your CI/CD workflow for fully autonomous operation.'
            )
        },
        {
          type: SECTION_TYPE_CONFIGURATION,
          title: s_('DiffblueCover|Access token'),
          description:
            format(
              s_(
                'You must have a GitLab access token for Diffblue Cover to access your project. ' \
                'Use a GitLab access token with at least the Developer role and the <code>api' \
                '</code> and <code>write_repository</code> permissions. Configuration details ' \
                'can be found in the %{diffblue_link_config}.'
              ).html_safe,
              diffbllue_link_config: diffblue_config_link
            )
            s_(
              'You must have a GitLab access token for Diffblue Cover to access your project. ' \
              'Use a GitLab access token with at least the Developer role and ' \
              'the &lt;code&gt;api&lt;/code&gt; and &lt;code&gt;write_repository&lt;/code&gt; permissions. ' \
              'Configuration details can be found in the ' \
              '&lt;a href=https://docs.diffblue.com/features/cover-pipeline/cover-pipeline-for' \
              '-gitlab/configuration#integration-config&gt;Diffblue documentation&lt;/a&gt;.'
            )
        }
      ]
    end

    def execute(_data) end

    def ci_variables
      return [] unless activated?

      [
        { key: 'DIFFBLUE_LICENSE_KEY', value: diffblue_license_key, public: false, masked: true },
        { key: 'DIFFBLUE_ACCESS_TOKEN_NAME', value: diffblue_access_token_name, public: false, masked: true },
        { key: 'DIFFBLUE_ACCESS_TOKEN', value: diffblue_access_token_secret, public: false, masked: true }
      ]
    end

    def testable?
      false
    end

    def self.diffblue_link_try
      ActionController::Base.helpers.link_to(
        s_('DiffblueCover|Try Diffblue Cover'),
        'https://www.diffblue.com/try-cover/gitlab/',
        target: '_blank',
        rel: 'noopener noreferrer'
      )
    end

    def self.diffblue_link_buy
      ActionController::Base.helpers.link_to(
        s_('DiffblueCover|Diffblue'),
        'https://www.diffblue.com/pricing/?utm_source=product&utm_medium=link&utm_campaign=gitlab-license-link',
        target: '_blank',
        rel: 'noopener noreferrer'
      )
    end

    def self.diffblue_link_config
      ActionController::Base.helpers.link_to(
        s_('DiffblueCover|Diffblue Documentation'),
        '=https://docs.diffblue.com/features/cover-pipeline/cover-pipeline-for-gitlab/configuration#integration-config',
        target: '_blank',
        rel: 'noopener noreferrer'
      )
    end
  end
end
