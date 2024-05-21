# frozen_string_literal: true

module Integrations
  class JiraServiceManagement < Integration
    include HasAvatar

    SECTION_TYPE_JIRA_SERVICE_MANAGEMENT = 'jira_service_management'

    validates :service_ids, presence: true, if: :activated?
    validate :validate_jira_connect_installation_exists

    field :service_ids,
      section: SECTION_TYPE_JIRA_SERVICE_MANAGEMENT,
      required: false,
      title: -> { s_("JiraService|JSM Service ID") },
      help: -> { s_("JiraService|Copy your service ID from JSM and paste here") }

    def self.title
      'Jira Service Management'
    end

    def self.description
      s_('JiraServiceManagement|Seamlessly create change requests when your team initiates deployments.')
    end

    def self.help
      # docs_link = ActionController::Base.helpers.link_to _('Learn more.'),
      # Rails.application.routes.url_helpers.help_page_url('user/project/integrations/jira_service_management')
      # , target: '_blank', rel: 'noopener noreferrer'
      safe_format('Seamlessly create change requests when your team initiates deployments. %{docs_link}')
    end

    def self.to_param
      'jira_service_management'
    end

    def self.supported_events
      []
    end

    def validate_jira_connect_installation_exists
      return unless JiraConnectInstallation.for_project(project).count < 1

      errors.add(:service_ids, 'In order to activate the integration setup <a target="_blank"
      rel="noopener noreferrer"
      href="https://marketplace.atlassian.com/apps/1221011/gitlab-for-jira-cloud">GitLab for Jira</a> first.')
    end
  end
end
