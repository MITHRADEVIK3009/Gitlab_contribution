# frozen_string_literal: true

require 'spec_helper'

RSpec.describe GitlabSubscriptions::AddOnPurchases::SelfManaged::BroadcastMessageService, feature_category: :subscription_management do
  let(:service) { described_class.new(license) }

  describe '#execute' do
    subject(:execute) { service.execute }

    context 'when license is not self-managed' do
      let(:license) { create(:license) }

      before do
        allow(license).to receive(:self_managed?).and_return(false)
      end

      it 'does not create broadcast messages' do
        expect { execute }.not_to change { System::BroadcastMessage.count }
      end
    end

    context 'when license has no restrictions' do
      let(:license) do
        create(:license).tap do |license|
          license.data = build(:gitlab_license, restrictions: nil).export
          license.save!(validate: false)
        end
      end

      before do
        allow(license).to receive(:self_managed?).and_return(true)
      end

      it 'does not create broadcast messages' do
        expect { execute }.not_to change { System::BroadcastMessage.count }
      end
    end

    context 'when license is self-managed with Duo Amazon Q add-on' do
      let(:expires_on) { 30.days.from_now.to_date }

      def create_duo_amazon_q_license(quantity:, is_trial:, expires_on: nil)
        base_license = build(:gitlab_license,
          plan: License::ULTIMATE_PLAN,
          restrictions: {
            plan: License::ULTIMATE_PLAN,
            trial: is_trial,
            add_on_products: {
              duo_amazon_q: [
                {
                  "quantity" => quantity,
                  "started_on" => Date.current.to_s,
                  "expires_on" => expires_on&.to_s,
                  "purchase_xid" => "C-DUO-AMAZON-Q-001",
                  "trial" => is_trial
                }
              ]
            }
          })

        license = create(:license, data: base_license.export)

        allow(license).to receive(:self_managed?).and_return(true)

        license
      end

      context 'when Duo Amazon Q add-on is not active' do
        let(:license) { create_duo_amazon_q_license(quantity: 0, is_trial: false) }

        it 'does not create broadcast messages' do
          expect { execute }.not_to change { System::BroadcastMessage.count }
        end
      end

      context 'when Duo Amazon Q add-on is active' do
        context 'with active trial license' do
          let(:license) { create_duo_amazon_q_license(quantity: 10, is_trial: true, expires_on: expires_on) }

          before do
            allow(license).to receive(:expired?).and_return(false)
          end

          it 'creates a blue banner message for active trial' do
            freeze_time do
              expect { execute }.to change { System::BroadcastMessage.count }.by(1)

              message = System::BroadcastMessage.last
              expect(message).to have_attributes(
                message: "GitLab Duo with Amazon Q - Trial ends on #{expires_on.strftime('%B %-d, %Y')}",
                broadcast_type: 'banner',
                theme: 'blue',
                starts_at: Time.current,
                ends_at: described_class::BROADCAST_MESSAGE_DURATION.from_now
              )
            end
          end

          it 'does not create duplicate messages when called multiple times' do
            freeze_time do
              # First execution creates the message
              expect { execute }.to change { System::BroadcastMessage.count }.by(1)

              # Use explicit calls instead of subject to avoid RSpec/RepeatedSubjectCall
              result = service.execute
              expect { result }.not_to change { System::BroadcastMessage.count }

              # Third execution should also not create another message
              result = service.execute
              expect { result }.not_to change { System::BroadcastMessage.count }
            end
          end

          it 'returns existing message when duplicate is attempted' do
            freeze_time do
              execute
              first_message = System::BroadcastMessage.last

              execute
              second_message = System::BroadcastMessage.last

              expect(first_message.id).to eq(second_message.id)
              expect(System::BroadcastMessage.count).to eq(1)
            end
          end
        end

        context 'with expired trial license' do
          let(:license) { create_duo_amazon_q_license(quantity: 10, is_trial: true, expires_on: expires_on) }

          before do
            allow(license).to receive(:expired?).and_return(true)
          end

          it 'creates a red banner message for expired trial' do
            freeze_time do
              expect { execute }.to change { System::BroadcastMessage.count }.by(1)

              message = System::BroadcastMessage.last
              expect(message).to have_attributes(
                message: "Your trial of Ultimate with GitLab Duo Enterprise has ended",
                broadcast_type: 'banner',
                theme: 'red',
                starts_at: Time.current,
                ends_at: described_class::BROADCAST_MESSAGE_DURATION.from_now
              )
            end
          end

          it 'does not create duplicate expired trial messages' do
            freeze_time do
              # First execution creates the message
              expect { execute }.to change { System::BroadcastMessage.count }.by(1)

              # Use explicit call instead of subject to avoid RSpec/RepeatedSubjectCall
              result = service.execute
              expect { result }.not_to change { System::BroadcastMessage.count }
            end
          end
        end

        context 'with non-trial license' do
          let(:license) { create_duo_amazon_q_license(quantity: 10, is_trial: false) }

          it 'does not create broadcast messages' do
            expect { execute }.not_to change { System::BroadcastMessage.count }
          end
        end

        context 'when checking deduplication' do
          let(:license) { create_duo_amazon_q_license(quantity: 10, is_trial: true, expires_on: expires_on) }

          before do
            allow(license).to receive(:expired?).and_return(false)
          end

          it 'does not create duplicate when existing message has not expired' do
            freeze_time do
              System::BroadcastMessage.create!(
                message: "GitLab Duo with Amazon Q - Trial ends on #{expires_on.strftime('%B %-d, %Y')}",
                starts_at: 1.hour.ago,
                ends_at: 1.week.from_now,
                broadcast_type: :banner,
                theme: :blue
              )

              expect { execute }.not_to change { System::BroadcastMessage.count }
            end
          end

          it 'creates new message when existing message has expired' do
            freeze_time do
              System::BroadcastMessage.create!(
                message: "GitLab Duo with Amazon Q - Trial ends on #{expires_on.strftime('%B %-d, %Y')}",
                starts_at: 2.weeks.ago,
                ends_at: 1.week.ago, # Expired
                broadcast_type: :banner,
                theme: :blue
              )

              expect { execute }.to change { System::BroadcastMessage.count }.by(1)
            end
          end

          it 'handles different themes separately' do
            freeze_time do
              System::BroadcastMessage.create!(
                message: "Your trial of Ultimate with GitLab Duo Enterprise has ended",
                starts_at: Time.current,
                ends_at: 1.week.from_now,
                broadcast_type: :banner,
                theme: :red
              )

              expect { execute }.to change { System::BroadcastMessage.count }.by(1)

              new_message = System::BroadcastMessage.last
              expect(new_message.theme).to eq('blue')
            end
          end
        end
      end
    end
  end
end
