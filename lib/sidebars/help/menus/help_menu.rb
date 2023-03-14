# frozen_string_literal: true

module Sidebars
  module Help
    module Menus
      class HelpMenu < ::Sidebars::Menu
        override :link
        def link
          help_path
        end

        override :title
        def title
          _('Help')
        end

        override :render?
        def render?
          !!context.current_user
        end

        override :active_routes
        def active_routes
          { controller: ['root', 'help'] }
        end
      end
    end
  end
end
