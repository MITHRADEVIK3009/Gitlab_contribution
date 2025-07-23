# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Geo::SystemCheck::GeoDatabaseConfiguredCheck, :silence_stdout, feature_category: :geo_replication do
  include ::EE::GeoHelpers

  subject(:geo_database_configured_check) { described_class.new }

  after do
    unstub_geo_database_configured
  end

  describe '#multi_check', :reestablished_active_record_base do
    it "checks database configuration" do
      stub_database_state(geo_database_configured_check, configured: false)

      expect(geo_database_configured_check).to receive(:try_fixing_it)
                                                 .with(described_class::WRONG_CONFIGURATION_MESSAGE)
      expect(geo_database_configured_check).to receive(:for_more_information)
                                                 .with(geo_database_configured_check.database_docs)
      expect(geo_database_configured_check.multi_check).to be_falsey
    end

    it "checks database configuration" do
      stub_database_state(geo_database_configured_check, connected: false)

      expect(geo_database_configured_check).to receive(:try_fixing_it)
                                                 .with(described_class::UNHEALTHY_CONNECTION_MESSAGE)

      expect(geo_database_configured_check.multi_check).to be_falsey
    end

    it "checks table existence" do
      stub_database_state(geo_database_configured_check, tables: false)

      expect(geo_database_configured_check).to receive(:try_fixing_it).with(described_class::NO_TABLES_MESSAGE)

      expect(geo_database_configured_check.multi_check).to be_falsey
    end

    it "checks if existing database is being reused" do
      stub_database_state(geo_database_configured_check, fresh: false)

      expect(geo_database_configured_check).to receive(:try_fixing_it)
                                                 .with(described_class::REUSING_EXISTING_DATABASE_MESSAGE)
      expect(geo_database_configured_check).to receive(:for_more_information)
                                                 .with(geo_database_configured_check.troubleshooting_docs)

      expect(geo_database_configured_check.multi_check).to be_falsey
    end

    it "returns true when all checks passed" do
      stub_database_state(geo_database_configured_check)

      expect(geo_database_configured_check).not_to receive(:try_fixing_it)

      expect(geo_database_configured_check.multi_check).to be_truthy
    end
  end

  def stub_database_state(subject, configured: true, connected: true, tables: true, fresh: true)
    allow(subject).to receive(:needs_migration?).and_return(!tables)

    allow(::Gitlab::Geo).to receive(:geo_database_configured?).and_return(configured)
    allow(::Geo::TrackingBase).to receive(:connected?).and_return(connected)

    allow_next_instance_of(::Gitlab::Geo::HealthCheck) do |health_check|
      allow(health_check).to receive(:reusing_existing_tracking_database?).and_return(!fresh)
    end
  end
end
