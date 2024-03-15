# frozen_string_literal: true

module Sidebars
  module UserSettings
    module Menus
      class BetaProgramMenu < ::Sidebars::Menu
        include ::Sidebars::Concerns::RenderIfLoggedIn

        override :link
        def link
          profile_beta_program_path
        end

        override :title
        def title
          _('Experimental features')
        end

        override :sprite_icon
        def sprite_icon
          'preferences'
        end

        override :active_routes
        def active_routes
          { controller: :beta_program }
        end
      end
    end
  end
end
