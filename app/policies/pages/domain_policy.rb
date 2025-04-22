# frozen_string_literal: true

module Pages
  class DomainPolicy < BasePolicy
    delegate { @subject.project }
    # Adding this rule for the admin users
    rule { admin }.policy do
      enable :read_pages_domain
      enable :update_pages_domain
    end

    rule { can?(:update_pages) }.policy do
      enable :read_pages_domain
      enable :update_pages_domain
    end

    rule { can?(:read_pages) }.policy do
      enable :read_pages_domain
    end
  end
end
