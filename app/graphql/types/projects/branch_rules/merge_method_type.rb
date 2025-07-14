# frozen_string_literal: true

module Types
  module Projects
    module BranchRules
      class MergeMethodType < Types::BaseObject
        graphql_name 'MergeMethod'
        description 'Merge method overrides for a protected branch'
        accepts ::Projects::MergeMethod
        authorize :read_merge_method
        present_using ::Projects::BranchRules::MergeMethodPresenter

        field :option,
          GraphQL::Types::String,
          null: false,
          description: 'Human-readable description of the merge method.',
          method: :human_merge_method

        field :help_text,
          GraphQL::Types::String,
          null: false,
          description: 'Help text for the merge method.'
      end
    end
  end
end
