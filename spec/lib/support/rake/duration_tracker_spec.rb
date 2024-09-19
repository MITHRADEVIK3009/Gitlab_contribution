# frozen_string_literal: true

RSpec.describe Support::Rake::DurationTracker do
  describe '.instance' do
    it 'returns the current instance' do
      current_instance = described_class.instance

      expect(current_instance).to be_instance_of(described_class)
      expect(described_class.instance).to be(current_instance)
    end
  end

  it 'prints all reports in order and a summary' do
    freeze_time do
      subject.report_start

      subject.report_duration('fast-task', 0.0085)
      subject.report_duration('barking', 3.14159)
      subject.report_duration('update', 81)

      travel_to(Time.now + 81 + 3.14159 + 0.0085) do
        expect { subject.print_report! }.to output(
          <<~REPORT
                \n#{described_class::DIVIDER}
                Updated successfully!

                fast-task: <0.01s
                barking: 3.142s
                update: 81s

                Took 84.15 seconds
                #{described_class::DIVIDER}
          REPORT
        ).to_stdout
      end
    end
  end

  it 'allows configuring the success verb' do
    subject.report_start
    subject.report_duration('fast-task', 0.0085)

    expect { subject.print_report!(verb: 'reconfigured') }.to output(/\nReconfigured successfully!\n/).to_stdout
  end

  context 'when there are no durations' do
    it 'prints nothing' do
      expect { subject.print_report! }.to output('').to_stdout.and output('').to_stderr
    end
  end

  context 'when report_start is never called' do
    it 'prints nothing' do
      subject.report_duration('bogus', 0.0)
      expect { subject.print_report! }.to output('').to_stdout.and output('').to_stderr
    end
  end
end
