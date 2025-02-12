# frozen_string_literal: true

require_relative '../gdk/task_helpers'

desc 'Run GitLab migrations'
task 'gitlab-db-migrate' do
  puts
  raise 'Failed to start migration dependencies.' unless GDK::Command::Start.new.run(['rails-migration-dependencies'])
  raise 'Migration failed.' unless GDK::TaskHelpers::RailsMigration.new.migrate
end
