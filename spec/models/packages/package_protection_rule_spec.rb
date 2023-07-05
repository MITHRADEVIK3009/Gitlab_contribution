# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Packages::PackageProtectionRule, type: :model, feature_category: :package_registry do
  it_behaves_like 'having unique enum values'

  describe 'factories' do
    it do
      package_protection_rule = create(:package_protection_rule)
      expect(package_protection_rule).to be_valid
    end
  end

  describe 'relationships' do
    it { is_expected.to belong_to(:project).inverse_of(:package_protection_rules).required }
  end

  describe 'enums' do
    describe '#package_type' do
      # As discussed in https://gitlab.com/groups/gitlab-org/-/epics/5574#note_1437348728,
      # we focus on the package type `npm` at the moment.
      # Other package types will be added later.
      it { is_expected.to define_enum_for(:package_type).with_values(npm: 2) }
    end
  end

  describe 'validations' do
    subject { build(:package_protection_rule) }

    it { is_expected.to validate_presence_of(:package_name_pattern) }
    it { is_expected.to validate_presence_of(:package_type) }
    it { is_expected.to validate_presence_of(:push_protected_up_to_access_level) }
    it { is_expected.to validate_uniqueness_of(:package_name_pattern).scoped_to(:project_id, :package_type) }

    describe '#package_name_pattern' do
      it { is_expected.to allow_value("my/domain/com/my-package").for(:package_name_pattern) }
      it { is_expected.to allow_value("my/domain/com/my-package*").for(:package_name_pattern) }
      it { is_expected.to allow_value("*****my/domain/com/my-package*****").for(:package_name_pattern) }

      # Special cases
      it { is_expected.to allow_value("my/domain/com/my package with whitespace").for(:package_name_pattern) }
      it { is_expected.to allow_value("my/domain/com/my-package-with-umlauts-üäö").for(:package_name_pattern) }

      it do
        is_expected.to(
          allow_value("my/domain/com/my-package-with-special-characters-~!@#$%^&()<>?").for(:package_name_pattern)
        )
      end
    end
  end

  describe ".for_package_name" do
    context "with several package protection rule scenarios" do
      let_it_be(:package_protection_rule) do
        create(:package_protection_rule, package_name_pattern: "my/domain/com/my-package")
      end

      let_it_be(:package_protection_rule_with_wildcard_start) do
        create(:package_protection_rule, package_name_pattern: "*my/domain/com/my-package-with-wildcard-start")
      end

      let_it_be(:package_protection_rule_with_wildcard_end) do
        create(:package_protection_rule, package_name_pattern: "my/domain/com/my-package-with-wildcard-end*")
      end

      let_it_be(:package_protection_rule_with_wildcard_inbetween) do
        create(:package_protection_rule, package_name_pattern: "my/domain/com/*my-package-with-wildcard-inbetween")
      end

      let_it_be(:package_protection_rule_with_wildcard_multiples) do
        create(:package_protection_rule, package_name_pattern: "**my/domain/com/**my-package-with-wildcard-multiple**")
      end

      let_it_be(:package_protection_rule_with_unsupported_regex_characters) do
        create(:package_protection_rule,
          package_name_pattern: "my/domain/com/my-package-with-unsupported-regex-characters.+")
      end

      using RSpec::Parameterized::TableSyntax

      where(:package_name, :match_or_not) do
        "my/domain/com/my-package"                                       | true
        "my/domain/com/my-package-2"                                     | false

        "my/domain/com/my-package-with-wildcard-start"                   | true
        "my/domain/com/my-package-with-wildcard-start-any"               | false
        "any-my/domain/com/my-package-with-wildcard-start"               | true
        "any-my/domain/com/my-package-with-wildcard-start-any"           | false

        "my/domain/com/my-package-with-wildcard-end"                     | true
        "my/domain/com/my-package-with-wildcard-end-any"                 | true
        "any-my/domain/com/my-package-with-wildcard-end"                 | false
        "any-my/domain/com/my-package-with-wildcard-end-any"             | false

        "my/domain/com/my-package-with-wildcard-inbetween"               | true
        "my/domain/com/any-my-package-with-wildcard-inbetween"           | true
        "my/domain/com/any-my-package-my-package-wildcard-inbetween-any" | false

        "my/domain/com/my-package-with-wildcard-multiple"                | true
        "any-my/domain/com/any-my-package-with-wildcard-multiple-any"    | true
        "****my/domain/com/****my-package-with-wildcard-multiple****"    | true
        "any-other/domain/com/any-my-package-with-wildcard-multiple-any" | false

        "my/domain/com/my-package-with-unsupported-regex-characters.+"   | true
        "my/domain/com/my-package-with-unsupported-regex-characters."    | false
        "my/domain/com/my-package-with-unsupported-regex-characters"     | false
        "my/domain/com/my-package-with-unsupported-regex-characters-any" | false

        nil                                                              | false
        ""                                                               | false
        "any_package"                                                    | false
      end

      with_them do
        it do
          if match_or_not
            expect(described_class.for_package_name(package_name)).to exist
          else
            expect(described_class.for_package_name(package_name)).not_to exist
          end
        end
      end
    end
  end

  describe ".push_protection_applicable_for_access_level" do
    context "with different scenarios" do
      let_it_be(:ppr_for_developer) do
        create(:package_protection_rule, package_name_pattern: "package-name-pattern-for-developer",
          push_protected_up_to_access_level: Gitlab::Access::DEVELOPER)
      end

      let_it_be(:ppr_for_maintainer) do
        create(:package_protection_rule, package_name_pattern: "package-name-pattern-for-maintainer",
          push_protected_up_to_access_level: Gitlab::Access::MAINTAINER)
      end

      let_it_be(:ppr_for_owner) do
        create(:package_protection_rule, package_name_pattern: "package-name-pattern-for-owner",
          push_protected_up_to_access_level: Gitlab::Access::OWNER)
      end

      let_it_be(:ppr_for_no_access) do
        create(:package_protection_rule, package_name_pattern: "package-name-pattern-for-no_access",
          push_protected_up_to_access_level: Gitlab::Access::NO_ACCESS)
      end

      let_it_be(:access_level_guest) { Gitlab::Access::GUEST }
      let_it_be(:access_level_reporter) { Gitlab::Access::REPORTER }
      let_it_be(:access_level_developer) { Gitlab::Access::DEVELOPER }
      let_it_be(:access_level_maintainer) { Gitlab::Access::MAINTAINER }
      let_it_be(:access_level_no_access) { Gitlab::Access::NO_ACCESS }
      let_it_be(:access_level_owner) { Gitlab::Access::OWNER }

      using RSpec::Parameterized::TableSyntax

      # rubocop:disable Layout/LineLength
      where(:push_protected_up_to_access_level, :expected_package_protection_rules) do
        ref(:access_level_guest)      | [ref(:ppr_for_developer), ref(:ppr_for_maintainer), ref(:ppr_for_owner), ref(:ppr_for_no_access)]
        ref(:access_level_reporter)   | [ref(:ppr_for_developer), ref(:ppr_for_maintainer), ref(:ppr_for_owner), ref(:ppr_for_no_access)]
        ref(:access_level_developer)  | [ref(:ppr_for_developer), ref(:ppr_for_maintainer), ref(:ppr_for_owner), ref(:ppr_for_no_access)]
        ref(:access_level_maintainer) | [ref(:ppr_for_maintainer), ref(:ppr_for_owner), ref(:ppr_for_no_access)]
        ref(:access_level_owner)      | [ref(:ppr_for_owner), ref(:ppr_for_no_access)]

        # Special cases
        nil                           | []
        0                             | [ref(:ppr_for_developer), ref(:ppr_for_maintainer), ref(:ppr_for_owner), ref(:ppr_for_no_access)]
        -1                            | [ref(:ppr_for_developer), ref(:ppr_for_maintainer), ref(:ppr_for_owner), ref(:ppr_for_no_access)]
      end
      # rubocop:enable Layout/LineLength

      with_them do
        subject { described_class.push_protection_applicable_for_access_level(push_protected_up_to_access_level) }

        it { is_expected.to eq expected_package_protection_rules }
      end
    end
  end

  describe ".for_package_type" do
    let_it_be(:ppr_for_npm) do
      create(:package_protection_rule, package_type: :npm)
    end

    it { expect(described_class.for_package_type(:npm)).to eq [ppr_for_npm] }
    it { expect(described_class.for_package_type("npm")).to eq [ppr_for_npm] }
    it { expect(described_class.for_package_type(Packages::Package.package_types.fetch(:npm))).to eq [ppr_for_npm] }

    it { expect(described_class.for_package_type("")).to eq [] }
    it { expect(described_class.for_package_type(nil)).to eq [] }
    it { expect(described_class.for_package_type(Packages::Package.package_types.fetch(:pypi))).to eq [] }
  end
end
