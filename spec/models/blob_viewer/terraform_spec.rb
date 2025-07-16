# frozen_string_literal: true

require 'spec_helper'

RSpec.describe BlobViewer::Terraform, feature_category: :source_code_management do
  it 'supports .tf and .tfvars extensions' do
    expect(described_class.extensions).to include('.tf', '.tfvars')
    expect(described_class.binary?).to be false
    expect(described_class.switcher_title).to eq('Terraform')
    expect(described_class.switcher_icon).to eq('doc-code')
  end
end
