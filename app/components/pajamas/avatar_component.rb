# frozen_string_literal: true

module Pajamas
  module AvatarUtils
    AVATAR_SIZES = {
      xxs: 16,
      xs: 24,
      sm: 32,
      lg: 48,
      xl: 64,
      xxl: 96
    }.freeze

    def self.avatar_size_from_symbol(symbol)
      AVATAR_SIZES.fetch(symbol, 64)
    end
  end

  AvatarEmail = Struct.new(:email) do
    def name
      email
    end
  end
  class AvatarComponent < Pajamas::Component
    include Gitlab::Utils::StrongMemoize

    # @param item [User, Project, Group, AvatarEmail]
    # @param alt [String] text for the alt tag
    # @param class [String] custom CSS class(es)
    # @param [Symbol] size in symbol (e.g., :xs, :sm, :lg)
    # @param [Hash] avatar_options
    def initialize(item, alt: nil, class: "", size: :xl, avatar_options: {})
      @item = item
      @alt = alt
      @class = binding.local_variable_get(:class)
      @size = AvatarUtils.avatar_size_from_symbol(size) if size.is_a?(Symbol)
      @size = filter_attribute(size.to_i, SIZE_OPTIONS, default: 64) if size.is_a?(Integer)
      @avatar_options = avatar_options
    end

    SIZE_OPTIONS = [16, 24, 32, 48, 64, 96].freeze

    private

    def avatar_classes
      classes = ["gl-avatar", "gl-avatar-s#{@size}", @class]
      classes.push("gl-avatar-circle") if @item.is_a?(User) || @item.is_a?(AvatarEmail)
      classes.push("gl-rounded-base!") if @item.is_a?(Project) || @item.is_a?(Group)

      unless src
        classes.push("gl-avatar-identicon")
        classes.push("gl-avatar-identicon-bg#{((@item.id || 0) % 7) + 1}")
      end

      classes.join(' ')
    end

    def src
      strong_memoize(:src) do
        if @item.is_a?(User)
          # Users show a gravatar instead of an identicon. Also avatars of
          # blocked users are only shown if the current_user is an admin.
          # To not duplicate this logic, we are using existing helpers here.
          current_user = begin
            helpers.current_user
          rescue StandardError
            nil
          end
          helpers.avatar_icon_for_user(@item, @size, current_user: current_user)
        elsif @item.is_a?(AvatarEmail)
          helpers.avatar_icon_for_email(@item.email, @size)
        elsif @item.try(:avatar_url)
          "#{@item.avatar_url}?width=#{@size}"
        end
      end
    end

    def srcset
      return unless src

      retina_src = src.gsub(/(?<=width=)#{@size}+/, (@size * 2).to_s)
      "#{src} 1x, #{retina_src} 2x"
    end

    def alt
      @alt || @item.name
    end

    def initial
      @item.name[0, 1].upcase
    end
  end
end
