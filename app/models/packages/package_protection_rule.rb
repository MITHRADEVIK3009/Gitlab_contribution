# frozen_string_literal: true

module Packages
  class PackageProtectionRule < ApplicationRecord
    # At the moment, we limit the enum to the package type `npm`. We can extend this at a later stage.
    enum package_type: Packages::Package.package_types.slice(:npm)

    belongs_to :project, optional: false, inverse_of: :package_protection_rules

    validates :package_name_pattern, presence: true
    validates :package_name_pattern, uniqueness: { scope: [:project_id, :package_type] },
      if: :package_name_pattern_changed?
    validates :package_type, presence: true
    validates :push_protected_up_to_access_level,
      inclusion: { in: [Gitlab::Access::NO_ACCESS, *Gitlab::Access.all_values] }
    validates :push_protected_up_to_access_level, presence: true

    scope :for_package_type, ->(package_type) { where(package_type: package_type) }

    # We want to allow wildcard pattern (`*`) for the field `package_name_pattern`, e.g. `@my-scope/my_package_*`, etc.
    # Therefore, we need to preprocess the field value before the LIKE clause is evaluated,
    # e.g. convert wildcard character (`*`) to LIKE match character (`%`), escape certain character, etc.
    scope :for_package_name, ->(package_name) {
                               where_clause = %q{
                                 :package_name ILIKE REGEXP_REPLACE(
                                                       REGEXP_REPLACE(
                                                         REGEXP_REPLACE(
                                                           REGEXP_REPLACE(
                                                             package_name_pattern,
                                                             '\\\\', '\\\\\\\\', 'g'
                                                           ),
                                                           '\%', '\%', 'g'
                                                         ),
                                                         '\_', '\_', 'g'
                                                       ),
                                                       '\*', '%', 'g'
                                                     )
                               }
                               where(where_clause, package_name: package_name.presence || "")
                             }
    scope :push_protection_applicable_for_access_level, ->(user_access_level) {
                                                          case user_access_level
                                                          when nil
                                                            none
                                                          else
                                                            where(push_protected_up_to_access_level: [
                                                              Gitlab::Access::NO_ACCESS,
                                                              user_access_level..
                                                            ])
                                                          end
                                                        }
  end
end
