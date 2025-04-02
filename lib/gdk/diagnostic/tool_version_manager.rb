# frozen_string_literal: true

module GDK
  module Diagnostic
    # Notifies users about the supported tool version manager and suggests migrating from asdf to mise.
    class ToolVersionManager < Base
      TITLE = 'Tool Version Manager'
      BROKEN_ASDF_VERSION = /v0\.16\.\d+/

      def success?
        using_mise? || using_custom_manager?
      end

      def detail(context = nil)
        return if success?

        messages = []
        messages << <<~MESSAGE if broken_asdf_version?
          ERROR: Your installed version of asdf (`#{current_asdf_version}`) has a bug that makes it incompatible with GDK.
          Please downgrade to `v0.15.0` or switch to `mise`.
        MESSAGE

        messages << <<~MESSAGE
          We're dropping support for asdf in GDK.

          You can still use asdf if you need to, for example outside of GDK. But it's no longer supported in GDK and won't be maintained going forward.

          Mise provides better supply chain security while running faster and avoiding the dependency installation problems that we had to manually fix with asdf.
        MESSAGE

        unless context == :update
          messages << <<~MESSAGE
            To migrate, run:
              gdk update
          MESSAGE
        end

        messages.join("\n")
      end

      def correct!
        GDK::Execute::Rake.new('mise:migrate').execute_in_gdk
      end

      private

      def using_mise?
        GDK.config.asdf.opt_out? && GDK.config.mise.enabled?
      end

      def using_custom_manager?
        GDK.config.asdf.opt_out? && !GDK.config.mise.enabled?
      end

      def broken_asdf_version?
        BROKEN_ASDF_VERSION.match?(current_asdf_version)
      end

      def current_asdf_version
        @current_asdf_version ||= GDK::Shellout.new('asdf').readlines.first
      rescue Errno::ENOENT
        @current_asdf_version = ''
      end
    end
  end
end
