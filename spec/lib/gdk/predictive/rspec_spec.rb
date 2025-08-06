# frozen_string_literal: true

RSpec.describe GDK::Predictive::Rspec do
  include ShelloutHelper

  let(:force) { false }
  let(:all_changed_files) { [] }
  let(:predictive_rspec) { described_class.new }

  subject { predictive_rspec.execute(force: force) }

  describe '#execute' do
    before do
      allow(predictive_rspec).to receive(:all_changed_files).and_return(all_changed_files)
    end

    context 'when changed files are empty' do
      it 'prints the no changes found message' do
        expect_output(:info, message: 'No changes detected. No tests will be run.')

        expect(subject).to be(true)
      end
    end

    context 'when changed files are present' do
      let(:all_changed_files) { ['app/models/user.rb'] }
      let(:changed_files) { all_changed_files.uniq.join("\n") }

      before do
        allow(predictive_rspec).to receive(:retrieve_static_test_mapping).and_return(static_test_mapping)
      end

      context 'when static mapping is empty' do
        let(:static_test_mapping) { '' }

        it 'warns about not finding related tests' do
          expect_output(:warn, message: "No tests related to the following changes were found:\n#{changed_files}")

          expect(subject).to be(true)
        end
      end

      context 'when static mapping contains tests' do
        let(:static_test_mapping) { 'spec/models/user_spec.rb' }
        let(:knapsack_report) { { 'spec/models/user_spec.rb' => 30.05 } }
        let(:tests_finished_message) { 'Tests run successfully!' }

        before do
          allow(predictive_rspec).to receive_messages(
            knapsack_report: knapsack_report,
            run_predicted_tests: tests_finished_message
          )
        end

        context 'with confirmation' do
          it 'prompts for confirmation before running the tests' do
            expect_output(:puts, message: "Testing against\n#{static_test_mapping}\nbased on the changes detected in the following files:\n#{changed_files}")
            expect_output(:puts, message: 'The estimated runtime of the tests is: 30s.')
            expect_output(:warn, message: 'Warning: If you are running tests for the first time, the setup might take a while.')
            expect_output(:prompt, message: 'Are you sure you want to continue? [y/N]')
            stub_prompt('y', "Are you sure you want to continue? [y/N]")
            expect_output(:puts, message: 'Running predicted tests ...')
            expect_output(:puts, message: tests_finished_message)

            expect(subject).to be(true)
          end
        end

        context 'when confirmation is skipped' do
          let(:force) { true }

          it 'skips the confirmation before running the tests' do
            expect_output(:puts, message: "Testing against\n#{static_test_mapping}\nbased on the changes detected in the following files:\n#{changed_files}")
            expect_output(:puts, message: 'The estimated runtime of the tests is: 30s.')
            expect_output(:warn, message: 'Warning: If you are running tests for the first time, the setup might take a while.')
            expect_output(:puts, message: 'Running predicted tests ...')
            expect_output(:puts, message: tests_finished_message)

            expect(subject).to be(true)
          end
        end

        context 'when expected runtime is under the threshold' do
          let(:knapsack_report) { { 'spec/models/user_spec.rb' => 0.05 } }

          it 'skips the confirmation before running the tests' do
            expect_output(:puts, message: "Testing against\n#{static_test_mapping}\nbased on the changes detected in the following files:\n#{changed_files}")
            expect_output(:puts, message: 'The estimated runtime of the tests is: 50ms.')
            expect_output(:warn, message: 'Warning: If you are running tests for the first time, the setup might take a while.')
            expect_output(:puts, message: 'Running predicted tests ...')
            expect_output(:puts, message: tests_finished_message)

            expect(subject).to be(true)
          end
        end
      end
    end
  end

  def expect_output(level, message: nil)
    expect(GDK::Output).to receive(level).with(message || no_args)
  end
end
