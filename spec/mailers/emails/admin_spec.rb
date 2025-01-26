# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Emails::Admin, feature_category: :notifications do
  include EmailSpec::Matchers
  include_context 'gitlab email notification'

  def new_instance_access_request(user)
    recipients = User.instance_access_request_approvers_to_be_notified
    # https://gitlab.com/gitlab-org/gitlab/-/issues/277016 will change this

    return true if recipients.empty?

    recipients.each do |recipient|
      mailer.instance_access_request_email(user, recipient).deliver_later
    end
  end

  def user_admin_rejection(name, email)
    mailer.user_admin_rejection_email(name, email).deliver_later
  end

  describe '#new_instance_access_request', :deliver_mails_inline do
    let_it_be(:user) { build_stubbed(:user, :blocked_pending_approval) }
    let_it_be(:admins) { build_stubbed_list(:admin, 12, :with_sign_ins) }

    before do
      reset_delivered_emails!
      stub_application_setting(require_admin_approval_after_user_signup: true)
    end

    it 'sends notification only to a maximum of ten most recently active instance admins' do # rubocop:disable RSpec/NoExpectationExample -- Expectation in should_only_email
      ten_most_recently_active_instance_admins = User.admins.active.sort_by(&:current_sign_in_at).last(10)

      new_instance_access_request(user)

      should_only_email(*ten_most_recently_active_instance_admins)
    end
  end

  describe '#user_admin_rejection', :deliver_mails_inline do
    let_it_be(:user) { build_stubbed(:user, :blocked_pending_approval) }

    before do
      reset_delivered_emails!
    end

    it 'sends the user a rejection email' do # rubocop:disable RSpec/NoExpectationExample -- Expectation in should_only_email
      user_admin_rejection(user.name, user.email)

      should_only_email(user)
    end
  end
end
