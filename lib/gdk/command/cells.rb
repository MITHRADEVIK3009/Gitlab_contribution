# frozen_string_literal: true

module GDK
  module Command
    class Cells < BaseCommand
      def run(args = [])
        subcommand = args.shift
        case subcommand
        when 'up'
          up
        when 'start'
          start
        when 'stop'
          stop
        when 'restart'
          restart
        when 'status'
          status
        when 'update'
          update
        else
          return run_in_cell(subcommand, args) if cell_manager.cell_exist?(subcommand)

          GDK::Output.warn('Usage: gdk cells up')
          GDK::Output.warn('       gdk cells start|stop|restart')
          GDK::Output.warn('       gdk cells status')
          GDK::Output.warn('       gdk cells update')
          GDK::Output.warn('       gdk cells <cell> <command...>')
          abort
        end
      end

      private

      def up
        cell_manager.up

        true
      end

      def update
        cell_manager.update

        true
      end

      def start
        cell_manager.start

        true
      end

      def restart
        cell_manager.restart
      end

      def run_in_cell(name, args = [])
        cell_manager.run_in_cell(name, args)

        true
      end

      def stop
        cell_manager.stop

        true
      end

      def status
        cell_manager.status

        true
      end

      def cell_manager
        @cell_manager ||= CellManager.new
      end
    end
  end
end
