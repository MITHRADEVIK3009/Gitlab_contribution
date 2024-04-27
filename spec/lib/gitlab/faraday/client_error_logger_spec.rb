# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Faraday::ClientErrorLogger, feature_category: :shared do
  let(:stubs) { Faraday::Adapter::Test::Stubs.new }
  let(:conn) do
    Faraday.new "http://target.url" do |b|
      b.adapter(:test, stubs)
      b.request :client_error_logger
    end
  end

  context 'with error logs for client errors' do
    subject(:call) { conn.get("sample") }

    before do
      stubs.get("sample") do |_env|
        [
          402,
          {},
          "bad request"
        ]
      end
    end

    it 'is a client error' do
      expect(call.status).to eq(402)
    end

    it 'logs the error' do
      expect(Gitlab::ErrorTracking).to receive(:log_exception).with(
        instance_of(Gitlab::Faraday::ClientRequestException)
      )

      call
      stubs.verify_stubbed_calls
    end
  end

  context 'when no error logs for server errors' do
    let(:call) { conn.get("sample") }

    before do
      stubs.get("sample") do |_env|
        [
          500,
          {},
          "internal server error"
        ]
      end
    end

    it 'is a internal server error' do
      expect(call.status).to eq(500)
    end

    it 'does not log the error' do
      expect(Gitlab::ErrorTracking).not_to receive(:log_exception).with(
        instance_of(Gitlab::Faraday::ClientRequestException)
      )

      call
      stubs.verify_stubbed_calls
    end
  end

  context 'with no log errors for non-client errors' do
    let(:call) { conn.get("sample") }

    before do
      stubs.get("sample") do |_env|
        [
          201,
          {},
          "successful request"
        ]
      end
    end

    it 'is a non client server error' do
      expect(call.status).to eq(201)
    end

    it 'does not log the error' do
      expect(Gitlab::ErrorTracking).not_to receive(:log_exception).with(
        instance_of(Gitlab::Faraday::ClientRequestException)
      )

      call
      stubs.verify_stubbed_calls
    end
  end
end
