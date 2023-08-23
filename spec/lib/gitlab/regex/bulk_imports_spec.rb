# frozen_string_literal: true

require 'fast_spec_helper'

# All specs that can be run with fast_spec_helper only
# See regex_requires_app_spec for tests that require the full spec_helper
RSpec.describe Gitlab::Regex::BulkImports, feature_category: :tooling do
  describe '.destination_namespace_path_regex_message' do
    subject { described_class.destination_namespace_path_regex_message }

    it {
      is_expected
        .to eq("must have a relative path structure with no HTTP " \
               "protocol characters, or leading or trailing forward slashes. Path segments must not start or " \
               "end with a special character, and must not contain consecutive special characters."
              )
    }
  end

  describe '.destination_namespace_path_regex' do
    subject { described_class.destination_namespace_path_regex }

    it { is_expected.not_to match('?gitlab') }
    it { is_expected.not_to match("Users's something") }
    it { is_expected.not_to match('/source') }
    it { is_expected.not_to match('http:') }
    it { is_expected.not_to match('https:') }
    it { is_expected.not_to match('example.com/?stuff=true') }
    it { is_expected.not_to match('example.com:5000/?stuff=true') }
    it { is_expected.not_to match('http://gitlab.example/gitlab-org/manage/import/gitlab-migration-test') }
    it { is_expected.not_to match('_good_for_me!') }
    it { is_expected.not_to match('good_for+you') }
    it { is_expected.not_to match('source/') }
    it { is_expected.not_to match('.source/full./path') }
    it { is_expected.not_to match('.source/.full/.path') }
    it { is_expected.not_to match('_source') }
    it { is_expected.not_to match('.source') }

    it { is_expected.to match('source') }
    it { is_expected.to match('source/full') }
    it { is_expected.to match('source/full/path') }
    it { is_expected.to match('sou_rce/fu-ll/pa.th') }
    it { is_expected.to match('domain_namespace') }
    it { is_expected.to match('gitlab-migration-test') }
    it { is_expected.to match('1-project-path') }
    it { is_expected.to match('e-project-path') }
    it { is_expected.to match('') } # empty string can be passed for destination_namespace in bulk_import POST request
  end

  describe '.source_full_path_regex_message' do
    subject { described_class.source_full_path_regex_message }

    it {
      is_expected
        .to eq(
          "must have a relative path structure with no HTTP " \
          "protocol characters, or leading or trailing forward slashes. Path segments must not start or " \
          "end with a special character, and must not contain consecutive special characters."
        )
    }
  end

  describe '.source_full_path_regex' do
    subject { described_class.source_full_path_regex }

    it { is_expected.not_to match("Users's something") }
    it { is_expected.not_to match('/source') }
    it { is_expected.not_to match('http:') }
    it { is_expected.not_to match('https:') }
    it { is_expected.not_to match('example.com/?stuff=true') }
    it { is_expected.not_to match('example.com:5000/?stuff=true') }
    it { is_expected.not_to match('http://gitlab.example/gitlab-org/manage/import/gitlab-migration-test') }
    it { is_expected.not_to match('source/') }
    it { is_expected.not_to match('') }
    it { is_expected.not_to match('.source/full./path') }
    it { is_expected.not_to match('?gitlab') }
    it { is_expected.not_to match('_good_for_me!') }
    it { is_expected.not_to match('group/@*%_my_other-project-----') }
    it { is_expected.not_to match('_foog-for-me!') }
    it { is_expected.not_to match('.source/full/path.') }

    it { is_expected.to match('good_for+you') }
    it { is_expected.to match('source') }
    it { is_expected.to match('.source') }
    it { is_expected.to match('_source') }
    it { is_expected.to match('source/full') }
    it { is_expected.to match('source/full/path') }
    it { is_expected.to match('domain_namespace') }
    it { is_expected.to match('gitlab-migration-test') }
    it { is_expected.to match('source/full/path-') }
    it { is_expected.to match('.source/full/path') }
    it { is_expected.to match('.source/.full/.path') }
    it { is_expected.to match('source/full/.path') }
    it { is_expected.to match('source/full/..path') }
    it { is_expected.to match('source/full/---1path') }
    it { is_expected.to match('source/full/-___path') }
    it { is_expected.to match('source/full/path---') }
    it { is_expected.to match('group/__my_other-project-----') }
  end
end
