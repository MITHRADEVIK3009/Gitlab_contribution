# frozen_string_literal: true

RSpec.describe GDK::Command::ImportRegistryData do
  include ShelloutHelper

  let(:gdk_root) { Pathname.new('/home/git/gdk') }
  let(:prompt_response) { nil }

  before do
    stub_pg_bindir
    allow(GDK).to receive(:root).and_return(gdk_root)
    allow(GDK::Output).to receive(:error).with("registry.database.enabled must be set to false and registry.read_only_maintenance_enabled must be set to true to run the registry import")
    allow(GDK::Output).to receive(:warn).with("We're about to import the data in your container registry to the new metadata database registry. Once on the metadata registry you must continue to use it. Disabling it after this point causes the registry to lose visibility on all images written to it while the database was active.")
    allow(GDK::Output).to receive(:interactive?).and_return(true)
    allow(GDK::Output).to receive(:prompt).with('Are you sure? [y/N]').and_return(prompt_response)
  end

  context 'when the user does not have the correct configs' do
    before do
      # Simulate incorrect configuration by stubbing the config values
      allow(subject).to receive(:config).and_return(
        "registry" => {
          "read_only_maintenance_enabled" => false,
          "database" => {
            "enabled" => true
          }
        }
      )
    end

    it 'does not run' do
      expect(subject).not_to receive(:execute)

      subject.run
    end
  end

  context 'when the user has the correct configs' do
    before do
      # Simulate correct configuration by stubbing the config values
      allow(subject).to receive(:config).and_return(
        "registry" => {
          "read_only_maintenance_enabled" => true,
          "database" => {
            "enabled" => false
          }
        }
      )
    end

    context 'when the user does not accept / aborts the prompt' do
      let(:prompt_response) { 'no' }

      it 'does not run' do
        expect(subject).not_to receive(:execute)

        subject.run
      end
    end

    context 'when the user accepts the prompt' do
      let(:prompt_response) { 'yes' }

      it 'runs' do
        stub_tool_versions

        expect(Runit).to receive(:stop).with(quiet: true).and_return(true)
        expect(subject).to receive(:sleep).with(2).and_return(true).ordered
        expect(Runit).to receive(:start).with(['postgresql'], quiet: true).and_return(true)
        expect(subject).to receive(:sleep).with(2).and_return(true).ordered

        common_command = ['/usr/local/bin/psql', '--host=/home/git/gdk/postgresql', '--port=5432', '--dbname=gitlabhq_development', '-c']

        drop_database_command = common_command + ['drop database registry_dev']
        expect_shellout_stream(drop_database_command)

        create_database_command = common_command + ['create database registry_dev']
        expect_shellout_stream(create_database_command)

        migrate_database_command = '/home/git/gdk/support/migrate-registry'
        expect_shellout_stream(migrate_database_command)

        import_registry_command = '/home/git/gdk/support/import-registry'
        expect_shellout_stream(import_registry_command)

        subject.run
      end
    end
  end

  def expect_shellout_stream(command, output: '', success: true)
    double = gdk_shellout_double(stream: output, success?: success)
    expect_gdk_shellout_command(command, chdir: gdk_root).and_return(double)
  end
end
