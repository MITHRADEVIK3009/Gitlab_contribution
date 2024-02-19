# rubocop:disable all
# .form-group.gl-form-group
      #   = f.label :skype
      #   = f.text_field :skype, class: 'gl-form-input form-control gl-md-form-input-lg', placeholder: s_("Profiles|username")
      # .form-group.gl-form-group
      #   = f.label :linkedin
      #   = f.text_field :linkedin, class: 'gl-form-input form-control gl-md-form-input-lg'
      #   %small.form-text.text-gl-muted
      #     = s_("Profiles|Your LinkedIn profile name from linkedin.com/in/profilename")
      # .form-group.gl-form-group
      #   = f.label :twitter, _('X (formerly Twitter)')
      #   = f.text_field :twitter, class: 'gl-form-input form-control gl-md-form-input-lg', placeholder: s_("Profiles|@username")


      #   .form-group.gl-form-group
      #   = f.label :social_networks, _('Social networks')
      #   .dropdown
      #     %button.dropdown-menu-toggle.gl-btn.gl-btn-default{type: "button", data: {toggle: "dropdown"}}
      #       = _("Select social network")
      #       = sprite_icon("chevron-down")
      #     .dropdown-menu
      #       = link_to _("Skype"), "#", class: "dropdown-item", data: {social_network: "skype"}
      #       = link_to _("LinkedIn"), "#", class: "dropdown-item", data: {social_network: "linkedin"} 
      #       = link_to _("X (formerly Twitter)"), "#", class: "dropdown-item", data: {social_network: "twitter"}

      #   .js-social-network-fields
      #     .form-group.gl-form-group.js-skype-field{style: "display:none"}
      #       = f.label :skype
      #       = f.text_field :skype, class: 'gl-form-input form-control gl-md-form-input-lg', placeholder: s_("Profiles|username")

      #     .form-group.gl-form-group.js-linkedin-field{style: "display:none"}
      #       = f.label :linkedin
      #       = f.text_field :linkedin, class: 'gl-form-input form-control gl-md-form-input-lg'
      #       %small.form-text.text-gl-muted
      #         = s_("Profiles|Your LinkedIn profile name from linkedin.com/in/profilename")

      #     .form-group.gl-form-group.js-twitter-field{style: "display:none"}
      #       = f.label :twitter, _('X (formerly Twitter)')  
      #       = f.text_field :twitter, class: 'gl-form-input form-control gl-md-form-input-lg', placeholder: s_("Profiles|@username")
# rubocop:enable all
