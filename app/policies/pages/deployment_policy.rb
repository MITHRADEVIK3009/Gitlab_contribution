# frozen_string_literal: true

module Pages
  class DeploymentPolicy < BasePolicy
    delegate { @subject.project }

    rule { can?(:update_pages) }.policy do
      enable :read_pages_domains
      enable :update_pages_domains
    end
  end
end

Pages::DeploymentPolicy.prepend_mod_with('DeploymentPolicy')
