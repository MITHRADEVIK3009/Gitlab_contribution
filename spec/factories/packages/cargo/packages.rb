# frozen_string_literal: true

FactoryBot.define do
  factory :cargo_package, class: 'Packages::Cargo::Package', parent: :package do
    sequence(:name) { |n| "cargo-package-#{n}" }
    sequence(:version) { |n| "1.0.#{n}" }
    package_type { :cargo }

    package_files do
      [association(:package_file, :cargo, package: instance, file_name: "#{instance.name}-#{instance.version}.crate")]
    end

    cargo_metadatum do
      association(:cargo_metadatum, package: instance)
    end
  end
end
