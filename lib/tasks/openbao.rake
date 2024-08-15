# frozen_string_literal: true

require_relative '../gdk/open_bao'

namespace :openbao do
  desc 'configure openbao instance'
  task :configure do |_, _args|
    open_bao = GDK::OpenBao.new

    open_bao.configure
  end
end
