# frozen_string_literal: true

require 'rubocop_spec_helper'
require 'rspec-parameterized'
require_relative '../../../../rubocop/cop/gitlab/policy_condition_scope'

RSpec.describe RuboCop::Cop::Gitlab::PolicyConditionScope, feature_category: :system_access do
  using RSpec::Parameterized::TableSyntax

  shared_examples 'scope mismatch' do |scope, ivars, disallowed|
    it 'flags disallowed references' do
      scope_code = "scope: #{scope.inspect}"
      caret_line = (' ' * 8) + ('^' * scope_code.length)
      message = "Scope `#{scope}` uses disallowed references: #{disallowed}."

      expect_offense(<<~RUBY)
      condition(:example, #{scope_code}) do
                  #{caret_line} #{message}
        #{ivars}
      end
      RUBY
    end
  end

  shared_examples 'scope match' do |scope, ivars|
    it 'does not flag any offenses' do
      expect_no_offenses(<<~RUBY)
        condition(:example, scope: #{scope.inspect}) do
          #{ivars}
        end
      RUBY
    end
  end

  where(:scope, :ivars, :example_type, :disallowed) do
    :global           | ''                      | 'scope match'    | nil
    :global           | 'some_helper?'          | 'scope match'    | nil
    :global           | 'user.admin?'           | 'scope mismatch' | 'user'
    :global           | '@user.admin?'          | 'scope mismatch' | '@user'
    :global           | '@user == @subject'     | 'scope mismatch' | '@user, @subject'
    :user             | '@user.admin?'          | 'scope match'    | nil
    :user             | 'user.blocked?'         | 'scope match'    | nil
    :user             | '@subject.closed?'      | 'scope mismatch' | '@subject'
    :user             | '@unrelated'            | 'scope mismatch' | '@unrelated'
    :subject          | '@subject.closed?'      | 'scope match'    | nil
    :subject          | 'subject.banned?'       | 'scope match'    | nil
    :subject          | '@user.blocked?'        | 'scope mismatch' | '@user'
    :subject          | '@unrelated'            | 'scope mismatch' | '@unrelated'
    :subject_and_user | '@subject == @user'     | 'scope match'    | nil
    :subject_and_user | 'subject && user'       | 'scope match'    | nil
  end

  with_them do
    it_behaves_like params[:example_type], params[:scope], params[:ivars], params[:disallowed]
  end
end
