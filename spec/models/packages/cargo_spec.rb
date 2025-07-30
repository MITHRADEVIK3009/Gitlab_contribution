# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Packages::Cargo, feature_category: :package_registry do
  describe '.normalize_name' do
    it 'converts to lowercase' do
      expect(described_class.normalize_name('MyPackage')).to eq('mypackage')
    end

    it 'replaces underscores with hyphens' do
      expect(described_class.normalize_name('my_package')).to eq('my-package')
    end

    it 'handles multiple underscores' do
      expect(described_class.normalize_name('my_package_name')).to eq('my-package-name')
    end

    it 'handles mixed case and underscores' do
      expect(described_class.normalize_name('My_Package_Name')).to eq('my-package-name')
    end

    it 'handles names with numbers' do
      expect(described_class.normalize_name('my_package_123')).to eq('my-package-123')
    end

    it 'handles names that already have hyphens' do
      expect(described_class.normalize_name('my-package-name')).to eq('my-package-name')
    end

    it 'handles names with mixed underscores and hyphens' do
      expect(described_class.normalize_name('my_package-name')).to eq('my-package-name')
    end

    it 'handles empty string' do
      expect(described_class.normalize_name('')).to eq('')
    end

    it 'handles single character' do
      expect(described_class.normalize_name('A')).to eq('a')
    end

    it 'handles names with consecutive underscores' do
      expect(described_class.normalize_name('my__package')).to eq('my--package')
    end
  end

  describe '.normalize_version' do
    it 'removes build metadata from version' do
      expect(described_class.normalize_version('1.0.0+build123')).to eq('1.0.0')
    end

    it 'handles versions without build metadata' do
      expect(described_class.normalize_version('1.0.0')).to eq('1.0.0')
    end

    it 'handles complex build metadata' do
      expect(described_class.normalize_version('1.0.0+git.abc123.build456')).to eq('1.0.0')
    end

    it 'handles pre-release versions with build metadata' do
      expect(described_class.normalize_version('1.0.0-alpha.1+build123')).to eq('1.0.0-alpha.1')
    end

    it 'handles versions with multiple plus signs' do
      expect(described_class.normalize_version('1.0.0+build+123')).to eq('1.0.0')
    end

    it 'handles versions with special characters in build metadata' do
      expect(described_class.normalize_version('1.0.0+build.123.abc')).to eq('1.0.0')
    end

    it 'handles empty string' do
      expect(described_class.normalize_version('')).to eq('')
    end

    it 'handles version with only build metadata' do
      expect(described_class.normalize_version('+build123')).to eq('')
    end

    it 'handles version with multiple build metadata sections' do
      expect(described_class.normalize_version('1.0.0+build123+extra456')).to eq('1.0.0')
    end
  end
end
