# frozen_string_literal: true

module GDK
  module Command
    # Executes clickhouse client command with configured connection paras and any provided extra arguments
    class Clickhouse < BaseCommand
      def run(args = [])
        unless GDK.config.clickhouse.enabled?
          GDK::Output.error('ClickHouse is not enabled. Please check your gdk.yml configuration.', report_error: false)

          exit(-1)
        end

        exec(*command(args), chdir: GDK.root)
      end

      private

      def command(args = [])
        clickhouse = config.clickhouse

        base = %W[#{clickhouse.bin} client --port=#{clickhouse.tcp_port}]
        (base + args).flatten
      end
    end
  end
end
