# frozen_string_literal: true

module Pages
  class DomainPolicy < BasePolicy
    rule { can?(:update_pages) }.policy do
      enable :read_pages_domain
      enable :update_pages_domain
    end

    def read_pages_domain?
      can?(:read_pages_domain)
    end

    def update_pages_domain?
      can?(:update_pages_domain)
    end
  end
end
