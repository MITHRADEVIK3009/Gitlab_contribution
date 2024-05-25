# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Resolvers::UserStarredProjectsResolver, feature_category: :groups_and_projects do
  include GraphqlHelpers

  let_it_be(:user) { create(:user) }
  let_it_be(:project1) { create(:project, :public, creator: user, name: 'Project1') }
  let_it_be(:project2) { create(:project, :public, creator: user, name: 'Project2') }

  let(:current_user) { user }

  before_all do
    user.starred_projects = [project1, project2]
  end

  describe 'arguments' do
    it 'has the correct arguments' do
      expect(described_class.arguments.keys).to match_array(%w[search sort])
    end
  end

  describe '#resolve' do
    context 'when sort argument is provided' do
      it 'sorts starred projects by name in ascending order' do
        result = resolve_projects(sort: 'name_asc')
        expect(result.items.map(&:name)).to eq(%w[Project1 Project2])
      end

      it 'sorts starred projects by name in descending order' do
        result = resolve_projects(sort: 'name_desc')
        expect(result.items.map(&:name)).to eq(%w[Project2 Project1])
      end

      it 'sorts starred projects by id in ascending order' do
        result = resolve_projects(sort: 'id_asc')
        expect(result.items.map(&:id)).to eq([project1.id, project2.id])
      end

      it 'sorts starred projects by id in descending order' do
        result = resolve_projects(sort: 'id_desc')
        expect(result.items.map(&:id)).to eq([project2.id, project1.id])
      end
    end

    context 'when sort argument provided is invalid' do
      it 'returns all projects without any specific ordering' do
        result = resolve_projects(sort: 'does_not_exist')
        expect(result.items.map(&:id)).to match_array([project1.id, project2.id])
      end
    end

    context 'when sort argument is not provided' do
      it 'returns starred projects without sorting' do
        result = resolve_projects
        expect(result.items).to match_array([project1, project2])
      end
    end
  end

  private

  def resolve_projects(args = {})
    resolve(described_class, obj: user, args: args, ctx: { current_user: current_user })
  end
end
