# frozen_string_literal: true

module Ci
  class Variable < Ci::ApplicationRecord
    include Ci::HasVariable
    include Ci::Maskable
    include Ci::RawVariable
    include Ci::HasGroupEncryptionKey
    include Limitable
    include Presentable

    prepend HasEnvironmentScope

    belongs_to :project

    alias_attribute :secret_value, :value

    validates :key, uniqueness: {
      scope: [:project_id, :environment_scope],
      message: "(%{value}) has already been taken"
    }

    scope :unprotected, -> { where(protected: false) }
    scope :by_environment_scope, -> (environment_scope) { where(environment_scope: environment_scope) }
    scope :for_projects, ->(project_ids) { where(project_id: project_ids) }
    scope :for_group_and_descendants, ->(group) { for_projects(group.all_projects.pluck(:id)) }

    self.limit_name = 'project_ci_variables'
    self.limit_scope = :project

    def audit_details
      key
    end

    def group
      project.group
    end
  end
end
