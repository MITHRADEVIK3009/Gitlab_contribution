# frozen_string_literal: true

RSpec.describe GDK::Command::Predictive::Rspec do
  include ShelloutHelper

  let(:gdk_predictive) { described_class.new }
  let(:gdk_root) { Pathname.new('/home/git/gdk') }
  let(:args) { [] }
  let(:shellout) { double(run: true) } # rubocop:todo RSpec/VerifiedDoubles
  let(:changed_files) { 'changed_file.rb' }
  let(:static_test_mapping) { '' }
  let(:knapsack_report) { static_test_mapping.split.to_h { |test_file| [test_file, 20] } }

  subject { gdk_predictive.run(args) }

  describe '#run' do
    before do
      allow(gdk_predictive).to receive_messages(
        changed_files: changed_files,
        retrieve_static_test_mapping: static_test_mapping,
        knapsack_report: knapsack_report
      )
    end

    context 'when no tests are found for the changed files' do
      it 'displays no tests found message' do
        expect_output(:warn, message: "No tests related to the following changes were found:\n#{changed_files}")

        expect(subject).to be(true)
      end
    end

    context 'when tests are found for the changed files' do
      let(:static_test_mapping) { 'test1.rb test2.rb' }
      let(:estimated_runtime) { 0.05 }
      let(:test_finished_message) { 'Tests finished' }

      before do
        allow(gdk_predictive).to receive_messages(
          estimated_runtime: estimated_runtime,
          run_predicted_tests: test_finished_message
        )
      end

      it 'displays the list of tests and files' do
        expect_output(:puts, message: "Testing against\n#{static_test_mapping}\nbased on the changes detected in the following files:\n#{changed_files}")
        expect_output(:warn, message: 'Warning: If you are running tests for the first time, the setup might take a while.')
        stub_prompt('y', "The estimated runtime of the tests is: 50ms.\nAre you sure you want to continue? [y/N]")
        expect_output(:puts, message: 'Running predicted tests ...')
        expect_output(:puts, message: test_finished_message)

        expect(subject).to be(true)
      end
    end
  end

  def expect_output(level, message: nil)
    expect(GDK::Output).to receive(level).with(message || no_args)
  end
end
