# frozen_string_literal: true

module Projects
  class MergeMethodPolicy < ::BasePolicy
    delegate { @subject.branch_rule }

    rule { can?(:read_branch_rule) }.policy do
      enable :read_merge_method
    end

    rule { can?(:update_branch_rule) }.policy do
      enable :create_merge_method
      enable :update_merge_method
      enable :destroy_merge_method
    end
  end
end
