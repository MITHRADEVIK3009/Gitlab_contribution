# frozen_string_literal: true

FactoryBot.define do
  factory :cargo_metadatum, class: 'Packages::Cargo::Metadatum' do
    package { association(:cargo_package) }
    name { package.name }
    project { package.project }

    index_content do
      {
        name: package.name,
        deps: [
          {
            name: "dep_1",
            req: "^0.6"
          }
        ],
        vers: "0.1.0",
        cksum: "1234567890",
        v: 2
      }
    end
  end
end
