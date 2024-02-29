# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'getting a package list for a project', feature_category: :package_registry do
  include GraphqlHelpers

  let_it_be(:resource) { create(:project, :repository) }
  let_it_be(:current_user) { create(:user) }
  let_it_be(:project1) { resource }
  let_it_be(:project2) { resource }

  let(:resource_type) { :project }

  it_behaves_like 'group and project packages query'

  context 'when reading matching_package_protection_rule_for_current_user_exists' do
    let_it_be(:maven_package) do
      create(:maven_package, project: project1, name: 'maven-package', version: '6.0.0', created_at: 1.day.ago)
    end

    let_it_be(:npm_package) do
      create(:npm_package, project: project1, name: 'npm-package', version: '7.0.0', created_at: 4.days.ago)
    end

    let_it_be(:npm_package_no_match) do
      create(:npm_package, project: project1, name: 'other-npm-package', version: '7.0.0', created_at: 4.days.ago)
    end

    let_it_be(:npm_package_protection_rule) do
      create(:package_protection_rule, project: resource, package_name_pattern: npm_package.name, package_type: :npm,
        push_protected_up_to_access_level: :maintainer)
    end

    let(:query) do
      graphql_query_for(
        resource_type,
        { 'fullPath' => resource.full_path },
        query_graphql_field('packages', {}, fields)
      )
    end

    let(:fields) do
      <<~QUERY
        nodes {
          name
          packageType
          matchingPackageProtectionRuleExists
          matchingPackageProtectionRuleForCurrentUserExists
        }
      QUERY
    end

    context 'when package protection rule for package and user exists' do
      using RSpec::Parameterized::TableSyntax

      # rubocop:disable Layout/LineLength -- Avoid formatting to keep one-line table syntax
      where(:current_user_access_level, :expected_matching_package_protection_rule_for_current_user_exists, :expected_matching_package_protection_rule_exists) do
        :maintainer | true  | true
        :owner      | false | true
      end
      # rubocop:enable Layout/LineLength

      with_them do
        before do
          resource.send("add_#{current_user_access_level}", current_user)

          post_graphql(query, current_user: current_user)
        end

        it_behaves_like 'a working graphql query that returns data'

        it 'returns correct values for fields related to matching package protection rule' do
          expect(graphql_data_at(resource_type, :packages, :nodes)).to include(
            hash_including(
              'name' => npm_package.name,
              'packageType' => npm_package.package_type.upcase,
              "matchingPackageProtectionRuleExists" =>
                expected_matching_package_protection_rule_exists,
              "matchingPackageProtectionRuleForCurrentUserExists" =>
                expected_matching_package_protection_rule_for_current_user_exists
            ),
            hash_including(
              'name' => maven_package.name,
              'packageType' => maven_package.package_type.upcase,
              "matchingPackageProtectionRuleExists" => false,
              "matchingPackageProtectionRuleForCurrentUserExists" => false
            ),
            hash_including(
              'name' => npm_package_no_match.name,
              'packageType' => npm_package_no_match.package_type.upcase,
              "matchingPackageProtectionRuleExists" => false,
              "matchingPackageProtectionRuleForCurrentUserExists" => false
            )
          )
        end
      end
    end

    context "when feature flag ':packages_protected_packages' disabled" do
      before_all do
        resource.add_maintainer(current_user)
      end
      before do
        stub_feature_flags(packages_protected_packages: false)

        post_graphql(query, current_user: current_user)
      end

      it 'returns negative values for fields related to matching package protection rule' do
        graphql_data_at(resource_type, :packages, :nodes).each do |package|
          expect(package["matchingPackageProtectionRuleForCurrentUserExists"]).to eq false
          expect(package["matchingPackageProtectionRuleExists"]).to eq false
          expect(package).to include(
            "matchingPackageProtectionRuleForCurrentUserExists" => false,
            "matchingPackageProtectionRuleExists" => false
          )
        end
      end
    end
  end
end
