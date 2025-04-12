# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::StackProf, feature_category: :shared do
  describe '.install' do
    subject(:install) { described_class.install }

    before do
      allow(Gitlab::Runtime).to receive(:sidekiq?).and_return(false)
      allow(Gitlab::Cluster::LifecycleEvents).to receive(:on_worker_start)
    end

    it 'registers a worker start handler for non-Sidekiq processes' do
      expect(Gitlab::Cluster::LifecycleEvents).to receive(:on_worker_start)

      install
    end

    context 'when in Sidekiq' do
      let(:sidekiq_config) { instance_double(Sidekiq::Config, 'Sidekiq config') }

      before do
        allow(Gitlab::Runtime).to receive(:sidekiq?).and_return(true)
        allow(Sidekiq).to receive(:configure_server).and_yield(sidekiq_config)
      end

      it 'registers a startup handler for Sidekiq' do
        expect(sidekiq_config).to receive(:on).with(:startup)

        install
      end
    end
  end

  describe '.on_worker_start' do
    subject(:on_worker_start) { described_class.on_worker_start }

    let(:read_pipe) { instance_double(IO, 'read pipe') }
    let(:write_pipe) { instance_double(IO, 'write pipe') }
    let(:thread_double) { instance_double(Thread, 'thread') }

    before do
      allow(IO).to receive(:pipe).and_return([read_pipe, write_pipe])
      allow(Thread).to receive(:new).and_return(thread_double)
      allow(thread_double).to receive(:abort_on_exception=).with(true)
      allow(Signal).to receive(:trap)
      allow(described_class).to receive(:log_event)
    end

    it 'sets up a signal trap for SIGUSR2' do
      expect(Signal).to receive(:trap).with('SIGUSR2')

      on_worker_start
    end

    it 'logs a startup event' do
      expect(described_class).to receive(:log_event).with('listening for SIGUSR2 signal')

      on_worker_start
    end

    it 'creates a monitoring thread' do
      expect(Thread).to receive(:new).and_return(thread_double)
      expect(thread_double).to receive(:abort_on_exception=).with(true)

      on_worker_start
    end
  end

  describe '.log_event' do
    subject(:log_event) { described_class.log_event('test event', labels) }

    context 'when all labels are present' do
      let(:labels) { { label1: 'value1' } }

      it 'logs an event with the appropriate format' do
        allow(Process).to receive(:pid).and_return(12345)
        expected_log = {
          event: 'stackprof',
          message: 'test event',
          pid: 12345,
          label1: 'value1'
        }

        expect(Gitlab::AppJsonLogger).to receive(:info).with(expected_log)

        log_event
      end
    end

    context 'when some labels are nil' do
      let(:labels) { { label1: nil } }

      it 'omits nil labels' do
        allow(Process).to receive(:pid).and_return(12345)
        expected_log = {
          event: 'stackprof',
          message: 'test event',
          pid: 12345
        }

        expect(Gitlab::AppJsonLogger).to receive(:info).with(expected_log)

        log_event
      end
    end
  end

  describe '.interval' do
    context 'when mode is object' do
      subject(:interval) { described_class.interval(:object) }

      it 'returns DEFAULT_INTERVAL_EVENTS' do
        expect(interval).to eq(described_class::DEFAULT_INTERVAL_EVENTS)
      end
    end

    context 'when mode is cpu or wall' do
      it 'returns DEFAULT_INTERVAL_US for cpu mode' do
        expect(described_class.interval(:cpu)).to eq(described_class::DEFAULT_INTERVAL_US)
      end

      it 'returns DEFAULT_INTERVAL_US for wall mode' do
        expect(described_class.interval(:wall)).to eq(described_class::DEFAULT_INTERVAL_US)
      end
    end
  end
end
