# frozen_string_literal: true

module Sidebars
  module Help
    class Panel < ::Sidebars::Panel
      override :configure_menus
      def configure_menus
        add_menus
      end

      override :aria_label
      def aria_label
        _('Help center')
      end

      override :super_sidebar_context_header
      def super_sidebar_context_header
        @super_sidebar_context_header ||= {
          title: aria_label,
          icon: 'question-o'
        }
      end

      private

      def add_menus
        add_menu(Sidebars::Help::Menus::HelpMenu.new(context))
      end
    end
  end
end
Sidebars::Help::Panel.prepend_mod_with('Sidebars::Help::Panel')
