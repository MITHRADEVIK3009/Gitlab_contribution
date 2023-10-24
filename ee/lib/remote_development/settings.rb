# frozen_string_literal: true

module RemoteDevelopment
  class Settings
    # @return void
    # @param [::GitlabSettings::Settings] settings
    def self.initialize_settings(settings:)
      settings['remote_development'] ||= {}

      settings_and_defaults = [
        [:project_editor_image, ''],
        [:project_editor_tag, ''],
        [:project_cloner_image, ''],
        [:project_cloner_tag, '']
      ]

      settings_and_defaults.each do |setting_name, default_value|
        env_var_name = "GITLAB_REMOTE_DEVELOPMENT_#{setting_name.to_s.upcase}"
        # noinspection RubyResolve -
        settings.remote_development[setting_name.to_s] ||= ENV[env_var_name] || default_value
      end
    end
  end
end
