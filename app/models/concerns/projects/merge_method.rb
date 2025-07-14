# frozen_string_literal: true

module Projects
  module MergeMethod
    extend ActiveSupport::Concern

    included do
      enum :merge_method, { merge_commit: 0, rebase_merge: 1, ff: 2 }, prefix: :merge_method
    end

    def human_merge_method
      case merge_method
      when 'merge_commit' then s_('ProjectSettings|Merge commit')
      when 'rebase_merge' then s_('ProjectSettings|Merge commit with semi-linear history')
      when 'ff' then s_('ProjectSettings|Fast-forward merge')
      end
    end

    def fast_forward?
      merge_method == 'ff'
    end

    def rebase_merge?
      merge_method == 'rebase_merge'
    end

    def merge_commit?
      merge_method == 'merge_commit'
    end

    def branch_rule
      raise NotImplementedError
    end
  end
end
