# frozen_string_literal: true

module GDK
  module Diagnostic
    # Notifies users about the supported tool version manager and suggests migrating from asdf to mise.
    class ToolVersionManager < Base
      TITLE = 'Tool Version Manager'

      def success?
        using_mise? || using_custom_manager?
      end

      def detail
        return if success?

        <<~MESSAGE
          Starting March 1st, 2025, mise will replace asdf as the supported tool version manager for GDK.

          The main benefit of mise is better performance, and it removes the manual setup we had to do
          with asdf, like installing dependencies in the right order when they depend on each other.
          There's no need to install plugins separately as mise takes care of everything.

          You are currently using asdf. To migrate to mise, run:

          1. Go to your GDK directory:
            cd "#{GDK.config.gdk_root}"

          2. Run the migration task:
            make migrate-to-mise

          If you run into any issues during migration, please let us know in this issue: https://gitlab.com/gitlab-org/gitlab-development-kit/-/issues/2360.
        MESSAGE
      end

      private

      def using_mise?
        GDK.config.asdf.opt_out? && GDK.config.mise.enabled?
      end

      def using_custom_manager?
        GDK.config.asdf.opt_out? && !GDK.config.mise.enabled?
      end
    end
  end
end
