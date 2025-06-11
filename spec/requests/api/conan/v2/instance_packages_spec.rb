# frozen_string_literal: true

require 'spec_helper'

RSpec.describe API::Conan::V2::InstancePackages, feature_category: :package_registry do
  it_behaves_like 'conan v2 api endpoints', api_type: :instance
end
