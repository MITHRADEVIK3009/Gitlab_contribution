# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Kas::Encryptor, feature_category: :deployment_management do
  describe '#encryptor' do
    subject { described_class.new.encryptor }

    it 'is expected to be an instance of ActiveSupport::MessageEncryptor' do
      expect(subject).to be_an_instance_of(ActiveSupport::MessageEncryptor)
    end
  end
end
