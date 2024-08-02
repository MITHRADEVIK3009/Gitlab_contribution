# frozen_string_literal: true

module Support
  module Rake
    module TaskWithLogger
      def execute(...)
        # gdk-config.mk is included in the Makefile, so it must output
        # nothing, ever.
        return super if name == "gdk-config.mk"
        return super unless TaskWithSpinner.spinner_manager

        logger = TaskLogger.new(self)
        TaskLogger.set_current!(logger)
        super
        logger.cleanup!
      rescue StandardError => e
        warn e.message
        warn e.backtrace
        raise e, "#{name} failed!\nSee #{logger.file_path} for the task output.\n"
      ensure
        logger&.cleanup!(delete: false)
        TaskLogger.set_current!(nil)
      end
    end
  end
end
