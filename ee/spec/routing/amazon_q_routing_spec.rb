# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'AmazonQ routing', feature_category: :ai_agents do
  describe AmazonQ::QuickActionsController, 'routing' do
    it 'routes POST /-/amazon_q/create to quick_actions#create' do
      expect(post('/-/amazon_q/create'))
        .to route_to('amazon_q/quick_actions#create')
    end

    it 'routes POST /-/amazon_q/fix to quick_actions#fix' do
      expect(post('/-/amazon_q/fix'))
        .to route_to('amazon_q/quick_actions#fix')
    end

    it 'does not route GET /-/amazon_q/create' do
      expect(get('/-/amazon_q/create')).not_to be_routable
    end

    it 'does not route GET /-/amazon_q/fix' do
      expect(get('/-/amazon_q/fix')).not_to be_routable
    end

    it 'routes POST /-/amazon_q/create with note_id parameter' do
      expect(post('/-/amazon_q/create', params: { note_id: '1' }))
        .to route_to('amazon_q/quick_actions#create', note_id: '1')
    end

    it 'routes POST /-/amazon_q/fix with note_id parameter' do
      expect(post('/-/amazon_q/fix', params: { note_id: '1' }))
        .to route_to('amazon_q/quick_actions#fix', note_id: '1')
    end

    it 'routes POST /-/amazon_q/create with command parameter' do
      expect(post('/-/amazon_q/create', params: { command: 'custom_command' }))
        .to route_to('amazon_q/quick_actions#create', command: 'custom_command')
    end
  end
end
