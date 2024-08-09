# frozen_string_literal: true

require_relative '../gdk/open_bao'

namespace :openbao do
  desc 'boostrap openbao instance'
  task :configure do |_, _args|
    GDK::OpenBao.new.execute
  end
end
