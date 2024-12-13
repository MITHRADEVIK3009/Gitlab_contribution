# frozen_string_literal: true

RSpec.describe GDK::Diagnostic do
  describe '.all' do
    it 'creates instances of all GDK::Diagnostic classes' do
      expect { described_class.all }.not_to raise_error
    end

    it 'contains only diagnostic classes' do
      diagnostic_classes = [
        GDK::Diagnostic::Bundler,
        GDK::Diagnostic::Chromedriver,
        GDK::Diagnostic::Configuration,
        GDK::Diagnostic::Dependencies,
        GDK::Diagnostic::Environment,
        GDK::Diagnostic::FileWatches,
        GDK::Diagnostic::Geo,
        GDK::Diagnostic::GitMaintenance,
        GDK::Diagnostic::Gitaly,
        GDK::Diagnostic::Gitlab,
        GDK::Diagnostic::Golang,
        GDK::Diagnostic::Hostname,
        GDK::Diagnostic::MacPorts,
        GDK::Diagnostic::MissingBinaries,
        GDK::Diagnostic::Nginx,
        GDK::Diagnostic::PendingMigrations,
        GDK::Diagnostic::Pguser,
        GDK::Diagnostic::Postgresql,
        GDK::Diagnostic::Praefect,
        GDK::Diagnostic::Ruby,
        GDK::Diagnostic::RvmAndAsdf,
        GDK::Diagnostic::StaleData,
        GDK::Diagnostic::StaleServices,
        GDK::Diagnostic::Status,
        GDK::Diagnostic::Telemetry,
        GDK::Diagnostic::Version,
        GDK::Diagnostic::Workerd
      ]

      expect(described_class.all.map(&:class)).to eq(diagnostic_classes)
    end
  end
end
