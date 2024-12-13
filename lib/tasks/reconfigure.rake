# frozen_string_literal: true

desc 'Reconfigure your GDK'
spinner_task reconfigure: Support::Rake::Reconfigure.make_tasks.map { |task| "reconfigure:make:#{task.target}" }.freeze

namespace :reconfigure do
  Support::Rake::Reconfigure.make_tasks.each do |make_task|
    desc "Run `make #{make_task.target}`"
    task "make:#{make_task.target}" do |t|
      t.skip! if make_task.skip?

      success = GDK.make(make_task.target).success?
      raise "make #{make_task.target} failed" unless success
    end
  end
end
