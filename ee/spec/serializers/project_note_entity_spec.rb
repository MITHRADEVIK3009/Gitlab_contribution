# frozen_string_literal: true

require 'spec_helper'

RSpec.describe ProjectNoteEntity do
  include Gitlab::Routing

  let_it_be(:project) { create(:project) }
  let_it_be(:note) { create(:note, project: project) }
  let_it_be(:user) { create(:user) }
  let_it_be(:amazon_q_service_account) { create(:user) }

  let(:request) { double('request', current_user: user, noteable: note.noteable) }
  let(:entity) { described_class.new(note, request: request) }

  subject { entity.as_json }

  before do
    stub_licensed_features(amazon_q: true)
  end

  describe '#amazon_q_fix_path' do
    context 'when Amazon Q is connected' do
      before do
        allow(Ai::AmazonQ).to receive(:connected?).and_return(true)
        allow(Ai::Setting.instance).to receive(:amazon_q_service_account_user).and_return(amazon_q_service_account)
      end

      context 'when the note author is the Amazon Q service account' do
        let(:note) { create(:note, project: project, author: amazon_q_service_account) }

        it 'includes the amazon_q_fix_path' do
          expect(subject).to include(:amazon_q_fix_path)
        end

        it 'returns the correct path' do
          expect(subject[:amazon_q_fix_path]).to eq(amazon_q_fix_path)
        end
      end

      context 'when the note author is not the Amazon Q service account' do
        it 'does not include the amazon_q_fix_path' do
          expect(subject).not_to include(:amazon_q_fix_path)
        end
      end
    end

    context 'when Amazon Q is not connected' do
      before do
        allow(Ai::AmazonQ).to receive(:connected?).and_return(false)
      end

      it 'does not include the amazon_q_fix_path' do
        expect(subject).not_to include(:amazon_q_fix_path)
      end
    end

    context 'when the project is not present' do
      let(:note) { create(:note, project: nil) }

      it 'does not include the amazon_q_fix_path' do
        expect(subject).not_to include(:amazon_q_fix_path)
      end
    end
  end
end
