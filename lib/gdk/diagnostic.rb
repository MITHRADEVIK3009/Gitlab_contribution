# frozen_string_literal: true

module GDK
  module Diagnostic
    def self.all
      klasses = %i[
        Bundler
        Chromedriver
        Configuration
        Dependencies
        Environment
        FileWatches
        Geo
        GitMaintenance
        Gitaly
        Gitlab
        Golang
        Hostname
        MacPorts
        MissingBinaries
        Nginx
        PendingMigrations
        Pguser
        Postgresql
        Praefect
        Ruby
        RvmAndAsdf
        StaleData
        StaleServices
        Status
        Telemetry
        Version
        Workerd
      ]

      klasses.map do |const|
        const_get(const).new
      end
    end
  end
end
