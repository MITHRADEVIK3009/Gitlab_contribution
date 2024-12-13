# frozen_string_literal: true

RSpec.describe GDK::Command::Reconfigure do
  context 'when reconfiguration fails' do
    it 'returns an error message' do
      stub_reconfigure(success: false)

      expect { subject.run }.to output(/Failed to reconfigure/).to_stderr.and output(/You can try the following that may be of assistance/).to_stdout
    end
  end

  context 'when reconfiguration succeeds' do
    it 'finishes without problem' do
      stub_reconfigure(success: true)
      expect(GDK::Output).to receive(:success).with('Successfully reconfigured!')

      expect { subject.run }.not_to raise_error
    end
  end

  def stub_reconfigure(success:)
    expect(Rake::Task).to receive(:[]).with(:reconfigure) do
      instance_double(Rake::Task, invoke: nil).tap do |task|
        expect(task).to receive(:invoke).and_raise(RuntimeError) unless success
      end
    end
  end
end
