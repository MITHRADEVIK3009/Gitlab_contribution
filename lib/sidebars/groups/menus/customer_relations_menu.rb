# frozen_string_literal: true

module Sidebars
  module Groups
    module Menus
      class CustomerRelationsMenu < ::Sidebars::Menu
        override :configure_menu_items
        def configure_menu_items
          add_item(contacts_menu_item) if can_read_contact?

          true
        end

        override :title
        def title
          _('Customer relations')
        end

        override :sprite_icon
        def sprite_icon
          'users'
        end

        override :render?
        def render?
          return false unless context.group.root?

          can_read_contact?
        end

        override :serialize_as_menu_item_args
        def serialize_as_menu_item_args
          nil
        end

        private

        def contacts_menu_item
          ::Sidebars::MenuItem.new(
            title: _('Customer relations'),
            link: group_crm_contacts_path(context.group),
            super_sidebar_parent: ::Sidebars::Groups::SuperSidebarMenus::PlanMenu,
            active_routes: { controller: 'groups/crm/contacts' },
            item_id: :crm_contacts
          )
        end

        def can_read_contact?
          can?(context.current_user, :read_crm_contact, context.group)
        end
      end
    end
  end
end
