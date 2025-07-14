# frozen_string_literal: true

module Types
  module Projects
    module BranchRules
      class MergeMethodSettingEnum < ::Types::BaseEnum
        graphql_name 'MergeMethodSetting'
        description 'Options for available merge methods for merge requests'

        value 'MERGE_COMMIT', description: 'Merge commit.', value: 0
        value 'REBASE_MERGE', description: 'Merge commit with semi-linear history.', value: 1
        value 'FF', description: 'Fast-forward merge.', value: 2
      end
    end
  end
end
