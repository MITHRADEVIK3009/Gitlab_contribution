# frozen_string_literal: true

module GDK
  module Command
    # Display status of all enabled services or specified ones only
    class Status < BaseCommand
      def run(args = [])
        sh = Runit.sv_shellout('status', args)
        sh&.readlines do |line|
          out.puts prettify_line(line)
        end
        print_ready_message if args.empty?
        true
      end

      private

      def services_dir
        config.gdk_root.join('services')
      end

      def prettify_line(line)
        if GDK.config.gdk.__debug
          line.gsub(%r{#{services_dir}/(\S+):}) { out.wrap_in_color($1, GDK::Output::COLOR_CODE_YELLOW) + ':' }
              .gsub('log: ', '')
              .gsub(' run:', '')
        else
          service = line[%r{#{services_dir}/(\S+):}, 1]
          time    = line[/(\d+)s/, 1]
          state   = line.include?('down:') ? 'down' : 'up'
          "#{state}: #{out.wrap_in_color(service, GDK::Output::COLOR_CODE_YELLOW)}: #{time}s"
        end
      end
    end
  end
end
