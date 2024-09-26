# frozen_string_literal: true

# Renders a accordion component
module Pajamas
  class AccordionItemComponent < Pajamas::Component
    attr_reader :header_class, :variant, :category

    delegate :sprite_icon, to: :helpers

    STATE_OPTIONS = [:opened, :closed].freeze

    # @param [String] title
    # @param [Symbol] state
    # @param [Symbol] variant
    # @param [Symbol] category
    # @param [String] header_class
    def initialize(title: nil, state: :closed, variant: :link, category: :primary, header_class: nil)
      @title = title
      @state = filter_attribute(state.to_sym, STATE_OPTIONS)
      @variant = variant
      @category = category
      @header_class = header_class
    end

    def icon
      @state == :opened ? "chevron-down" : "chevron-right"
    end

    def body_class
      @state == :opened ? { class: 'show' } : {}
    end

    def expanded
      @state == :opened
    end
  end
end
