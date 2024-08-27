# frozen_string_literal: true

module Resolvers
  module Repositories
    class TagsResolver < BaseResolver
      include Gitlab::Utils::StrongMemoize

      type Types::Repository::TagType.connection_type, null: true
      authorize :read_code

      argument :sort, Types::SortEnum,
        required: false,
        description: 'List tags by sort order.'

      calls_gitaly!

      alias_method :repository, :object

      def resolve(**args)
        authorize!(repository.project)

        ::TagsFinder.new(repository, args).execute

      rescue Gitlab::Git::InvalidPageToken
        raise "oh noes! invalid page token!"
      rescue Gitlab::Git::CommandError
        raise "oh noes! gitaly command error!"
      end
    end
  end
end
