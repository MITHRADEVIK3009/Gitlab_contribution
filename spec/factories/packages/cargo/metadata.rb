# frozen_string_literal: true

FactoryBot.define do
  factory :cargo_metadatum, class: 'Packages::Cargo::Metadatum' do
    package { association(:cargo_package) }
    name { package.name }

    index_content do
      {
        name: package.name,
        deps: []
      }
    end
  end
end
