# frozen_string_literal: true

FactoryBot.define do
  factory :package_protection_rule, class: 'Packages::PackageProtectionRule' do
    project
    package_name_pattern { 'my/company/app/my-app' }
    package_type { :npm }
    push_protected_up_to_access_level { Gitlab::Access::DEVELOPER }
  end
end
