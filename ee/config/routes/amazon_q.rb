# frozen_string_literal: true

namespace :amazon_q do
  post 'create', to: 'quick_actions#create'
  post 'fix', to: 'quick_actions#fix'
end
