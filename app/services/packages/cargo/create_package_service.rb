# frozen_string_literal: true

module Packages
  module Cargo
    class CreatePackageService < ::Packages::CreatePackageService
      include ::Gitlab::Utils::StrongMemoize

      ERROR_REASON_INVALID_PARAMETER = :invalid_parameter
      ERROR_RESPONSE_UNAUTHORIZED = ServiceResponse.error(message: 'Unauthorized', reason: :unauthorized)
      ERROR_RESPONSE_PACKAGE_PROTECTED = ServiceResponse.error(message: 'Package protected', reason: :package_protected)

      def execute
        return ERROR_RESPONSE_UNAUTHORIZED unless can_create_package?
        return ERROR_RESPONSE_PACKAGE_PROTECTED if package_protected?

        ::Packages::Package.transaction do
          meta = Packages::Cargo::Metadatum.new(
            package: created_package,
            project: project,
            index_content: params[:index_content],
            normalized_name: params[:normalized_name],
            normalized_version: params[:normalized_version]
          )

          raise ActiveRecord::RecordInvalid, meta unless meta.valid?

          Packages::Cargo::Metadatum.upsert(meta.attributes)

          ServiceResponse.success(payload: { package: created_package })
        end
      rescue ActiveRecord::RecordInvalid, ArgumentError => e
        ServiceResponse.error(message: e.message, reason: ERROR_REASON_INVALID_PARAMETER)
      end

      private

      def package_protected?
        super(package_name: params[:name], package_type: :cargo)
      end

      def created_package
        find_or_create_package!(::Packages::Cargo::Package)
      end
      strong_memoize_attr :created_package
    end
  end
end
