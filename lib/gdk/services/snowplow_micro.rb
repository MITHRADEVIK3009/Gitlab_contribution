# frozen_string_literal: true

module GDK
  module Services
    class SnowplowMicro < Base
      def name
        'snowplow-micro'
      end

      def enabled?
        config.snowplow_micro?
      end

      def command
        %(docker run --rm --mount type=bind,source=#{dir},destination=/config -p #{port}:9091 #{image} --collector-config /config/snowplow_micro.conf --iglu /config/iglu.json)
      end

      def dir
        config.gdk_root.join('snowplow')
      end

      def port
        config.snowplow_micro.port
      end

      def image
        config.snowplow_micro.image
      end
    end
  end
end
