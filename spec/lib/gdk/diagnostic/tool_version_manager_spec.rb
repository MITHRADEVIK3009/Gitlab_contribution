# frozen_string_literal: true

RSpec.describe GDK::Diagnostic::ToolVersionManager do
  let(:asdf_opt_out) { false }
  let(:mise_enabled) { false }
  let(:asdf_version) { 'version: v0.15.0' }

  before do
    allow(subject).to receive(:current_asdf_version).and_return(asdf_version)
    allow(GDK.config).to receive_message_chain(:asdf, :opt_out?).and_return(asdf_opt_out)
    allow(GDK.config).to receive_message_chain(:mise, :enabled?).and_return(mise_enabled)
  end

  describe '#success?' do
    context 'when mise is enabled and asdf is opted out' do
      let(:asdf_opt_out) { true }
      let(:mise_enabled) { true }

      it 'returns true' do
        expect(subject).to be_success
      end
    end

    context 'when a custom tool version manager is used' do
      let(:asdf_opt_out) { true }
      let(:mise_enabled) { false }

      it 'returns true' do
        expect(subject).to be_success
      end
    end

    context 'when asdf is enabled and mise is disabled' do
      let(:asdf_opt_out) { false }
      let(:mise_enabled) { false }

      it 'returns false' do
        expect(subject).not_to be_success
      end
    end
  end

  describe '#detail' do
    context 'when mise is enabled and asdf is opted out' do
      let(:asdf_opt_out) { true }
      let(:mise_enabled) { true }

      it 'returns no message' do
        expect(subject.detail).to be_nil
      end
    end

    context 'when a custom tool version manager is used' do
      let(:asdf_opt_out) { true }
      let(:mise_enabled) { false }

      it 'returns no message' do
        expect(subject.detail).to be_nil
      end
    end

    context 'when asdf is enabled and mise is disabled' do
      let(:asdf_opt_out) { false }
      let(:mise_enabled) { false }

      it 'returns a message with migration instructions by default' do
        expected = <<~MESSAGE
          We're dropping support for asdf in GDK.

          You can still use asdf if you need to, for example outside of GDK. But it's no longer supported in GDK and won't be maintained going forward.

          Mise provides better supply chain security while running faster and avoiding the dependency installation problems that we had to manually fix with asdf.

          To migrate, run:
            gdk update
        MESSAGE

        expect(subject.detail).to eq(expected)
      end

      context 'when context is :update' do
        it 'returns a message without migration instructions' do
          expected = <<~MESSAGE
            We're dropping support for asdf in GDK.

            You can still use asdf if you need to, for example outside of GDK. But it's no longer supported in GDK and won't be maintained going forward.

            Mise provides better supply chain security while running faster and avoiding the dependency installation problems that we had to manually fix with asdf.
          MESSAGE

          expect(subject.detail(:update)).to eq(expected)
        end
      end

      context 'with broken asdf version' do
        let(:asdf_version) { 'version: v0.16.0' }

        it 'returns an additional error' do
          expect(subject.detail).to include(<<~ERROR)
            ERROR: Your installed version of asdf (`#{asdf_version}`) has a bug that makes it incompatible with GDK.
            Please downgrade to `v0.15.0` or switch to `mise`.

            We're dropping support for asdf in GDK.
          ERROR
        end
      end
    end
  end
end
