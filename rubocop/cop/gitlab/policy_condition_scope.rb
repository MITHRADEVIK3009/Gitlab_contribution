# frozen_string_literal: true

module RuboCop
  module Cop
    module Gitlab
      # Detect wrong use of condition scope.
      #
      # @example
      #   # bad
      #   condition(:admin, scope: :global) { @user.admin? }
      #   condition(:closed, scope: :user) { @subject.closed? }
      #   condition(:blocked, scope: :subject) { @user.blocked? }
      #   condition(:unrelated, scope: :subject) { @another }
      #
      #   # good
      #   condition(:admin) { @user.admin? }
      #   condition(:closed, scope: :subject) { @subject.closed? }
      #   condition(:blocked, scope: :user) { @user.blocked? }
      #   condition(:unrelated) { @another }
      class PolicyConditionScope < RuboCop::Cop::Base
        MSG = 'Scope `%<scope>s` uses disallowed references: %<references>s.'

        SCOPE_ALLOWED_REFERENCES = {
          subject: %i[@subject subject],
          user: %i[@user user],
          global: []
        }.freeze

        def on_block(node)
          send_node = node.send_node

          case send_node.method_name
          when :condition
            scope = extract_scope_from_args(send_node.arguments)
            check_block(node, scope)
          when :with_options
            scope = extract_scope_from_args(send_node.arguments)
            return unless scope

            node.body&.each_node(:block) do |inner_block|
              check_block(inner_block, scope) if inner_block.method?(:condition)
            end
          end
        end

        def on_numblock(node)
          on_block(node)
        end

        private

        def extract_scope_from_args(args)
          args.each do |arg|
            next unless arg.hash_type?

            arg.pairs.each do |pair|
              key = pair.key
              value = pair.value
              return value.value if key.sym_type? && key.value == :scope && value.sym_type?
            end
          end

          nil
        end

        def check_block(block_node, scope)
          return unless SCOPE_ALLOWED_REFERENCES.key?(scope)

          used_references = extract_references(block_node)
          allowed_references = SCOPE_ALLOWED_REFERENCES[scope]
          disallowed = used_references - allowed_references

          return if disallowed.empty?

          scope_arg = find_scope_pair(block_node.send_node)
          add_offense(scope_arg || block_node.send_node,
            message: format(MSG, scope: scope, references: disallowed.join(', ')))
        end

        def extract_references(block_node)
          return [] unless block_node.body

          ivars = block_node.body.each_descendant(:ivar).map { |n| n.children.first }
          method_calls = block_node.body.each_descendant(:send)
          .select { |n| n.receiver.nil? }
          .map(&:method_name)

          (ivars + method_calls).uniq
        end

        def find_scope_pair(send_node)
          send_node.arguments.each do |arg|
            next unless arg.hash_type?

            arg.pairs.each do |pair|
              return pair if pair.key.sym_type? && pair.key.value == :scope
            end
          end

          nil
        end
      end
    end
  end
end
