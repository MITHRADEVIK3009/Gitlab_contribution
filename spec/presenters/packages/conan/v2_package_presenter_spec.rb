# frozen_string_literal: true

require 'spec_helper'

RSpec.describe ::Packages::Conan::V2PackagePresenter, factory_default: :keep, feature_category: :package_registry do
  let_it_be(:package) { create_default(:conan_package) }
  let_it_be(:params) { { recipe_revision: package.conan_recipe_revisions.first.revision } }

  describe '#recipe_files' do
    subject(:recipe_files) { described_class.new(package, params).recipe_files }

    it 'returns formatted recipe files' do
      expect(recipe_files).to eq({
        files: [
          { 'conanfile.py' => {} },
          { 'conanmanifest.txt' => {} }
        ]
      })
    end
  end
end
