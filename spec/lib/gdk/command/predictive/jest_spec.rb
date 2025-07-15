# frozen_string_literal: true

RSpec.describe GDK::Command::Predictive::Jest do
  include ShelloutHelper

  let(:gdk_predictive_jest) { described_class.new }
  let(:args) { [] }
  let(:shellout) { double(run: true) } # rubocop:todo RSpec/VerifiedDoubles
  let(:changed_js_files) { %w[changed_file.js changed_mjs_file.mjs] }
  let(:download_and_extract_fixtures) { 'We have found frontend fixtures at https://gitlab.com/fixture/example/url.tar.gz' }
  let(:jest_related_tests) { 'All tests passed.' }

  subject { gdk_predictive_jest.run(args) }

  describe '#run' do
    before do
      allow(gdk_predictive_jest).to receive(:changed_js_files).and_return(changed_js_files)
    end

    context 'when some JS files were changed' do
      before do
        allow(gdk_predictive_jest).to receive_messages(
          run_jest_related_tests: jest_related_tests,
          download_and_extract_fixtures: download_and_extract_fixtures
        )
      end

      it 'displays changes detected message' do
        expect_output(:info, message: "Detected changes in JavaScript files:\n#{changed_js_files}")

        expect(subject).to be(true)
      end
    end

    context 'when no JS files were changed' do
      let(:changed_js_files) { '' }

      it 'displays no changes found message' do
        expect_output(:info, message: 'No changes were detected in JavaScript files. Nothing to do.')

        expect(subject).to be(true)
      end
    end
  end

  def expect_output(level, message: nil)
    expect(GDK::Output).to receive(level).with(message || no_args)
  end
end
