# frozen_string_literal: true

RSpec.describe Support::Rake::TaskWithTelemetry do
  let(:rake) { Rake::Application.new }

  before do
    rake.load_rakefile
  end

  describe '#execute' do
    let(:telemetry) { false }

    before do
      allow(GDK::Telemetry).to receive(:telemetry_enabled?).and_return(telemetry)
    end

    it 'does not send telemetry' do
      task = new_task

      expect(GDK::Telemetry).not_to receive(:send_telemetry)
      expect(GDK::Telemetry).not_to receive(:flush_events)

      task.invoke
    end

    context 'with telemetry enabled' do
      let(:telemetry) { true }

      it 'sends telemetry' do
        task = new_task

        expect(GDK::Telemetry).to receive(:send_telemetry).with(true, 'rake test-task', hash_including(
          :duration,
          environment: GDK::Telemetry.environment,
          platform: GDK::Machine.platform,
          architecture: GDK::Machine.architecture
        ))
        expect(GDK::Telemetry).to receive(:flush_events)

        task.invoke
      end

      context 'when the command fails' do
        it 'sends telemetry and propagates the error' do
          task = new_task do
            raise StandardError
          end

          expect(GDK::Telemetry).to receive(:send_telemetry).with(false, 'rake test-task', hash_including(
            :duration,
            environment: GDK::Telemetry.environment,
            platform: GDK::Machine.platform,
            architecture: GDK::Machine.architecture
          ))
          expect(GDK::Telemetry).to receive(:flush_events)

          expect { task.invoke }.to raise_error(StandardError)
        end
      end
    end
  end

  def new_task
    Rake::Task.new('test-task', rake).enhance { yield if block_given? }
  end
end
