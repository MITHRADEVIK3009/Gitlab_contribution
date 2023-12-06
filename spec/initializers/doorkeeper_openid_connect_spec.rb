# frozen_string_literal: true

require 'spec_helper'
require_relative '../../config/initializers/doorkeeper_openid_connect'

RSpec.describe Doorkeeper::OpenidConnect.configuration, feature_category: :shared do
  describe '#issuer' do
    shared_examples_for 'ends with trailing slash' do
      specify do
        expect(subject.issuer).to end_with('/')
        expect(subject.issuer).not_to end_with('//')
      end
    end

    context 'when gitlab url does not have trailing slash' do
      before do
        stub_gitlab_url_with('http://gitlab.com')
      end

      it_behaves_like 'ends with trailing slash'
    end

    context 'when gitlab url has trailing slash' do
      before do
        stub_gitlab_url_with('http://gitlab.com/')
      end

      it_behaves_like 'ends with trailing slash'
    end

    def stub_gitlab_url_with(url)
      allow(Gitlab.config.gitlab).to receive(:url).and_return(url)
    end
  end
end
