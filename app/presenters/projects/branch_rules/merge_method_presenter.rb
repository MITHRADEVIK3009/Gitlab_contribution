# frozen_string_literal: true

module Projects
  module BranchRules
    class MergeMethodPresenter < Gitlab::View::Presenter::Delegated
      presents ::Projects::BranchRules::MergeMethod

      def help_text
        case merge_method
        when 'merge_commit'
          'Every merge creates a merge commit.'
        when 'rebase_merge'
          'Every merge creates a merge commit.
           Merging is only allowed when the source branch is up-to-date with its target.'
        when 'ff'
          'No merge commits are created. Fast-forward merges only.'
        end
      end
    end
  end
end
