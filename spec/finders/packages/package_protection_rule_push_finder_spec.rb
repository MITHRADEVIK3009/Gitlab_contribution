# frozen_string_literal: true

require 'spec_helper'

RSpec.describe ::Packages::PackageProtectionRulePushFinder, feature_category: :package_registry do
  include_context 'ProjectPolicy context'

  let_it_be(:project) { private_project }
  let_it_be(:package_protection_rule) do
    create(:package_protection_rule,
      project: project,
      package_type: :npm,
      push_protected_up_to_access_level: Gitlab::Access::OWNER
    )
  end

  let(:current_user) { project.owner }
  let(:package) do
    build(:package,
      project: project,
      name: package_protection_rule.package_name_pattern,
      package_type: package_protection_rule.package_type
    )
  end

  let(:access_level_developer) { Gitlab::Access::DEVELOPER }
  let(:access_level_maintainer) { Gitlab::Access::MAINTAINER }
  let(:access_level_owner) { Gitlab::Access::OWNER }

  describe "#initialize" do
    subject { described_class.new(package, current_user) }

    it { is_expected.to be_present }
    it { is_expected.to be_a described_class }

    context 'without package' do
      let(:package) { nil }

      it { expect { subject }.to raise_error ArgumentError }
    end

    context 'without current_user' do
      let(:current_user) { nil }

      it { expect { subject }.to raise_error ArgumentError }
    end
  end

  describe "#execute" do
    let(:finder) { described_class.new(package, current_user) }

    subject { finder.execute }

    describe "with different users and protection levels" do
      using RSpec::Parameterized::TableSyntax

      where(:current_user, :push_protected_up_to_access_level, :expected_package_protection_rules) do
        ref(:non_member) | ref(:access_level_developer)  | []
        ref(:guest)      | ref(:access_level_developer)  | [ref(:package_protection_rule)]
        ref(:reporter)   | ref(:access_level_developer)  | [ref(:package_protection_rule)]
        ref(:developer)  | ref(:access_level_developer)  | [ref(:package_protection_rule)]
        ref(:maintainer) | ref(:access_level_developer)  | []
        ref(:owner)      | ref(:access_level_developer)  | []

        ref(:developer)  | ref(:access_level_maintainer) | [ref(:package_protection_rule)]
        ref(:maintainer) | ref(:access_level_maintainer) | [ref(:package_protection_rule)]
        ref(:owner)      | ref(:access_level_maintainer) | []

        ref(:maintainer) | ref(:access_level_owner)      | [ref(:package_protection_rule)]
        ref(:owner)      | ref(:access_level_owner)      | [ref(:package_protection_rule)]
      end

      with_them do
        before do
          package_protection_rule.reload.update!(push_protected_up_to_access_level: push_protected_up_to_access_level)
        end

        it { is_expected.to match_array expected_package_protection_rules }
      end
    end

    describe "with admin mode enabled", :enable_admin_mode do
      using RSpec::Parameterized::TableSyntax

      where(:current_user, :push_protected_up_to_access_level, :expected_package_protection_rules) do
        ref(:admin)      | ref(:access_level_developer)  | []
        ref(:admin)      | ref(:access_level_maintainer) | []
        ref(:admin)      | ref(:access_level_owner)      | []
      end

      with_them do
        before do
          package_protection_rule.reload.update!(push_protected_up_to_access_level: push_protected_up_to_access_level)
        end

        it { is_expected.to match_array expected_package_protection_rules }
      end
    end

    context 'with wildcard-based matching package protection rule' do
      let_it_be(:package_protection_rule_wildcard) do
        create(:package_protection_rule,
          project: project,
          package_name_pattern: "#{package_protection_rule.package_name_pattern}*",
          push_protected_up_to_access_level: Gitlab::Access::OWNER
        )
      end

      it { is_expected.to be_an Array }
      it { is_expected.to contain_exactly(package_protection_rule, package_protection_rule_wildcard) }
    end

    context 'with non-matching package protection rule' do
      before do
        package.assign_attributes(
          name: "#{package_protection_rule.package_name_pattern}_no_match"
        )
      end

      it { is_expected.to be_an Array }
      it { is_expected.to be_empty }
    end

    context 'for package of non-matching package_type' do
      before do
        package.assign_attributes(package_type: :maven)
      end

      it { is_expected.to be_an Array }
      it { is_expected.to be_empty }
    end
  end
end
