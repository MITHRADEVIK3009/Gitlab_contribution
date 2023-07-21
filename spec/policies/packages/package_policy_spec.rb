# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Packages::PackagePolicy, feature_category: :package_registry do
  include_context 'ProjectPolicy context'

  let(:package) { build(:package, project: project) }
  let(:project) { private_project }

  subject(:policy) { described_class.new(user, package) }

  describe 'ability :read_package' do
    context 'when the user is part of the project' do
      let(:user) { reporter }

      it 'allows read_package' do
        expect(policy).to be_allowed(:read_package)
      end
    end

    context 'when the user is not part of the project' do
      let(:user) { non_member }

      it 'disallows read_package for any Package' do
        expect(policy).to be_disallowed(:read_package)
      end
    end
  end

  describe 'ability :create_package' do
    let(:user) { developer }

    context "without package protection rules" do
      it { is_expected.to be_allowed(:create_package) }
    end

    context "with package protection rules" do
      let(:package) { build(:npm_package, project: project) }

      context "when feature flag disabled" do
        before do
          stub_feature_flags(packages_protected_packages: false)

          create(:package_protection_rule,
            package_name_pattern: package.name,
            package_type: package.package_type,
            project: package.project,
            push_protected_up_to_access_level: Gitlab::Access::NO_ACCESS
          )
        end

        it { is_expected.to be_allowed(:create_package) }
      end

      describe "permission table", :enable_admin_mode do
        let_it_be(:package_private_project) { create(:npm_package, project: private_project) }

        let(:access_level_developer) { Gitlab::Access::DEVELOPER }
        let(:access_level_maintainer) { Gitlab::Access::MAINTAINER }
        let(:access_level_no_access) { Gitlab::Access::NO_ACCESS }
        let(:access_level_owner) { Gitlab::Access::OWNER }

        using RSpec::Parameterized::TableSyntax

        where(:user, :package, :push_protected_up_to_access_level, :expect_to_be_allowed) do
          ref(:anonymous)  | ref(:package_private_project) | ref(:access_level_developer)  | false
          ref(:non_member) | ref(:package_private_project) | ref(:access_level_developer)  | false
          ref(:guest)      | ref(:package_private_project) | ref(:access_level_developer)  | false
          ref(:reporter)   | ref(:package_private_project) | ref(:access_level_developer)  | false
          ref(:developer)  | ref(:package_private_project) | ref(:access_level_developer)  | false
          ref(:maintainer) | ref(:package_private_project) | ref(:access_level_developer)  | true
          ref(:owner)      | ref(:package_private_project) | ref(:access_level_developer)  | true
          ref(:admin)      | ref(:package_private_project) | ref(:access_level_developer)  | true

          ref(:developer)  | ref(:package_private_project) | ref(:access_level_maintainer) | false
          ref(:maintainer) | ref(:package_private_project) | ref(:access_level_maintainer) | false
          ref(:owner)      | ref(:package_private_project) | ref(:access_level_maintainer) | true
          ref(:admin)      | ref(:package_private_project) | ref(:access_level_maintainer) | true

          ref(:maintainer) | ref(:package_private_project) | ref(:access_level_owner)      | false
          ref(:owner)      | ref(:package_private_project) | ref(:access_level_owner)      | false
          ref(:admin)      | ref(:package_private_project) | ref(:access_level_owner)      | true

          ref(:anonymous)  | ref(:package_private_project) | ref(:access_level_no_access)  | false
          ref(:non_member) | ref(:package_private_project) | ref(:access_level_no_access)  | false
          ref(:guest)      | ref(:package_private_project) | ref(:access_level_no_access)  | false
          ref(:reporter)   | ref(:package_private_project) | ref(:access_level_no_access)  | false
          ref(:developer)  | ref(:package_private_project) | ref(:access_level_no_access)  | false
          ref(:maintainer) | ref(:package_private_project) | ref(:access_level_no_access)  | false
          ref(:owner)      | ref(:package_private_project) | ref(:access_level_no_access)  | false
          ref(:admin)      | ref(:package_private_project) | ref(:access_level_no_access)  | false

          # # TODO: Tbd. behavior for packages of internal projects
          # ref(:developer) | ref(:package_internal_project) | ref(:access_level_developer)  | false
          # ...

          # # TODO: Tbd. behavior for packages of public projects
          # ref(:developer) | ref(:package_public_project) | ref(:access_level_developer)  | false
          # ...
        end

        with_them do
          before do
            create(:package_protection_rule,
              package_name_pattern: package.name,
              package_type: package.package_type,
              project: package.project,
              push_protected_up_to_access_level: push_protected_up_to_access_level
            )
          end

          it do
            if expect_to_be_allowed
              is_expected.to be_allowed(:create_package)
            else
              is_expected.to be_disallowed(:create_package)
            end
          end
        end
      end

      context "with wildcard package name pattern" do
        before do
          create(:package_protection_rule,
            # Convert the given package name into a `package_name_pattern` with a wildcard
            package_name_pattern: "#{package.name[..-3]}*",
            package_type: package.package_type,
            project: package.project,
            push_protected_up_to_access_level: Gitlab::Access::DEVELOPER
          )
        end

        it { is_expected.to be_disallowed(:create_package) }
      end

      context "with no matching package protection rule found" do
        before do
          create(:package_protection_rule,
            package_name_pattern: "#{package.name}_no_match",
            package_type: package.package_type,
            project: package.project,
            push_protected_up_to_access_level: Gitlab::Access::DEVELOPER
          )
        end

        it { is_expected.to be_allowed(:create_package) }
      end

      context 'with deploy token' do
        subject { described_class.new(deploy_token, package) }

        context 'with active write_package_registry_deploy_token scope' do
          let(:deploy_token) { create(:deploy_token, :project, write_package_registry: true, projects: [project]) }

          it { is_expected.to be_allowed(:create_package) }
        end
      end
    end
  end
end
