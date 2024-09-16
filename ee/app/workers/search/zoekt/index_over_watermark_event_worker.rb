# frozen_string_literal: true

module Search
  module Zoekt
    class IndexOverWatermarkEventWorker
      include Gitlab::EventStore::Subscriber
      prepend ::Geo::SkipSecondary

      feature_category :global_search
      idempotent!

      def handle_event(event)
        Search::Zoekt::Index.id_in(event.data[:index_ids]).update_all(state: watermark_state(event))
      end

      private

      def watermark_state(event)
        case event.data[:watermark]
        when Search::Zoekt::Index::STORAGE_HIGH_WATERMARK then :high_watermark_exceeded
        else
          :low_watermark_exceeded
        end
      end
    end
  end
end
