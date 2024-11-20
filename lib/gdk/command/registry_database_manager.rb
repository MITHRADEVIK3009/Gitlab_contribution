# frozen_string_literal: true

module GDK
  module Command
    module RegistryDatabaseManager
      def start_postgresql_service
        GDK::Command::Start.new.run(['postgresql', '--quiet'])
      end

      def stop_runit_services
        Runit.stop(quiet: true)
      end

      def wait_for_service_to_stop
        sleep(2) # Ensure runit has fully stopped
      end

      def drop_database(database_name)
        shellout(psql_cmd("drop database #{database_name}"))
      end

      def recreate_database(database_name)
        shellout(psql_cmd("create database #{database_name}"))
      end

      def migrate_database
        shellout(GDK.root.join('support', 'migrate-registry').to_s)
      end

      def import_registry_data
        shellout(GDK.root.join('support', 'import-registry').to_s)
      end

      def psql_cmd(command)
        GDK::Postgresql.new.psql_cmd(['-c'] + [command])
      end

      def shellout(command)
        sh = Shellout.new(command, chdir: GDK.root)
        sh.stream
        sh.success?
      end

      def reset_registry_database
        stop_runit_services
        wait_for_service_to_stop
        start_postgresql_service
        wait_for_service_to_stop
        drop_database('registry_dev')
        recreate_database('registry_dev')
        migrate_database
      end
    end
  end
end
