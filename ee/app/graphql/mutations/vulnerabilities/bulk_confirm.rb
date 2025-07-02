# frozen_string_literal: true

module Mutations
  module Vulnerabilities
    class BulkConfirm < BaseMutation
      graphql_name 'VulnerabilitiesConfirm'
      authorize :admin_vulnerability

      argument :vulnerability_ids,
        [::Types::GlobalIDType[::Vulnerability]],
        required: true,
        validates: { length: { minimum: 1, maximum: ::Vulnerabilities::BulkConfirmService::MAX_BATCH } },
        description: "IDs of the vulnerabilities to be confirmed (maximum " \
          "#{::Vulnerabilities::BulkConfirmService::MAX_BATCH} entries)."

      argument :comment,
        GraphQL::Types::String,
        required: false,
        description: "Comment why vulnerability was confirmed (maximum 50,000 characters)."

      field :vulnerabilities, [Types::VulnerabilityType],
        null: false,
        description: 'Vulnerabilities after state change.'

      def resolve(vulnerability_ids: [], comment: nil)
        return if Feature.disabled?(:confirm_multiple_vulnerabilities, current_user)

        ids = vulnerability_ids.map(&:model_id).uniq

        response = ::Vulnerabilities::BulkConfirmService.new(
          current_user,
          ids,
          comment
        ).execute

        {
          vulnerabilities: response[:vulnerabilities] || [],
          errors: response.success? ? [] : [response.message]
        }
      rescue Gitlab::Access::AccessDeniedError
        raise_resource_not_available_error!
      end
    end
  end
end
