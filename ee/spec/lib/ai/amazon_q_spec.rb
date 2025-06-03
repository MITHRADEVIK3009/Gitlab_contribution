# frozen_string_literal: true

require 'spec_helper'

using RSpec::Parameterized::TableSyntax

RSpec.describe Ai::AmazonQ, feature_category: :ai_abstraction_layer do
  let(:application_settings) { ::Gitlab::CurrentSettings.current_application_settings }

  describe '#connected?' do
    where(:q_available, :q_ready, :result) do
      true  | true  | true
      true  | false | false
      false | true  | false
      false | false | false
    end

    with_them do
      before do
        Ai::Setting.instance.update!(amazon_q_ready: q_ready)
        allow(described_class).to receive(:feature_available?).and_return(q_available)
      end

      it 'returns the expected result' do
        expect(described_class.connected?).to be result
      end
    end
  end

  describe '#feature_available?' do
    where(:add_on_purchase, :amazon_q_license_available, :cut_off_date, :result) do
      nil                | true  | 2.days.from_now | true
      :product_analytics | true  | 2.days.from_now | true
      :duo_amazon_q      | true  | 2.days.from_now | true
      :duo_amazon_q      | true  | 2.days.ago      | true
      :duo_pro           | true  | 2.days.from_now | false
      :duo_enterprise    | true  | 2.days.from_now | false
      :duo_pro           | true  | 2.days.from_now | false
      nil                | false | 2.days.from_now | false
    end

    with_them do
      before do
        create(:cloud_connector_access, data: {
          available_services: [
            { name: "amazon_q_integration", serviceStartTime: cut_off_date }
          ]
        })

        stub_licensed_features(amazon_q: amazon_q_license_available)

        create(:gitlab_subscription_add_on_purchase, add_on_purchase, namespace: nil) if add_on_purchase.present?
      end

      it 'returns the expected result' do
        expect(described_class.feature_available?).to eq(result)
      end
    end
  end

  describe '#feature_available_for_project?' do
    let_it_be(:group) { create(:group) }
    let_it_be(:project) { create(:project, group: group) }

    context 'with various combinations of settings' do
      where(:enabled, :app_duo_availability, :group_duo_availability, :project_duo_features_enabled, :namespace_duo_availability, :result) do
        false | :default_on  | :default_on  | true  | :default_on  | false
        true  | :never_on    | :default_on  | true  | :default_on  | false
        true  | :default_on  | :never_on    | true  | :default_on  | false
        true  | :default_on  | :default_on  | true  | :default_on  | true
        true  | :default_off | :default_on  | true  | :default_on  | true
        true  | :default_on  | :default_off | true  | :default_on  | true
        true  | :default_off | :default_off | true  | :default_on  | true
        true  | :default_on  | :default_on  | false | :default_on  | true
        true  | :default_off | :default_on  | false | :default_on  | false
        true  | :default_on  | :default_off | false | :default_on  | false
        true  | :default_off | :default_off | false | :default_on  | false
        true  | :default_on  | :default_on  | true  | :never_on    | false
        true  | :default_on  | :default_on  | true  | :default_off | false
        true  | :default_on  | :default_on  | false | :never_on    | false
        true  | :default_on  | :default_on  | false | :default_off | false
      end

      with_them do
        before do
          allow(described_class).to receive(:enabled?).and_return(enabled)
          allow(::Gitlab::CurrentSettings.current_application_settings)
            .to receive(:duo_availability).and_return(app_duo_availability)
          allow(group.namespace_settings).to receive(:duo_availability).and_return(group_duo_availability)
          allow(project.project_setting).to receive(:duo_features_enabled).and_return(project_duo_features_enabled)
          allow(project.namespace.namespace_settings).to receive(:duo_availability).and_return(namespace_duo_availability)
          allow(Rails.cache).to receive(:fetch).and_yield
        end

        it 'returns the expected result' do
          expect(described_class.feature_available_for_project?(project: project)).to eq(result)
        end
      end
    end

    context 'with edge cases' do
      context 'when project has no group' do
        let(:project_without_group) { build(:project, group: nil) }

        before do
          allow(described_class).to receive(:enabled?).and_return(true)
          allow(::Gitlab::CurrentSettings.current_application_settings)
            .to receive(:duo_availability).and_return(:default_on)
          allow(project_without_group.project_setting).to receive(:duo_features_enabled).and_return(false)
          allow(project_without_group.namespace.namespace_settings).to receive(:duo_availability).and_return(:default_on)
          allow(Rails.cache).to receive(:fetch).and_yield
        end

        it 'does not raise an error' do
          expect { described_class.feature_available_for_project?(project: project_without_group) }.not_to raise_error
        end

        it 'returns true when app settings are default_on' do
          expect(described_class.feature_available_for_project?(project: project_without_group)).to be(true)
        end

        it 'returns false when app settings are default_off' do
          allow(::Gitlab::CurrentSettings.current_application_settings)
            .to receive(:duo_availability).and_return(:default_off)
          expect(described_class.feature_available_for_project?(project: project_without_group)).to be(false)
        end

        it 'returns false when namespace settings are never_on' do
          allow(project_without_group.namespace.namespace_settings)
            .to receive(:duo_availability).and_return(:never_on)
          expect(described_class.feature_available_for_project?(project: project_without_group)).to be(false)
        end

        it 'returns false when namespace settings are default_off' do
          allow(project_without_group.namespace.namespace_settings)
            .to receive(:duo_availability).and_return(:default_off)
          expect(described_class.feature_available_for_project?(project: project_without_group)).to be(false)
        end
      end

      context 'when parent group has duo_availability set to default_off but direct group has default_on' do
        let_it_be(:parent_group) { create(:group) }
        let_it_be(:child_group) { create(:group, parent: parent_group) }
        let_it_be(:project_in_child) { create(:project, group: child_group) }

        before do
          allow(described_class).to receive(:enabled?).and_return(true)
          allow(::Gitlab::CurrentSettings.current_application_settings)
            .to receive(:duo_availability).and_return(:default_on)
          allow(parent_group.namespace_settings).to receive(:duo_availability).and_return(:default_off)
          allow(child_group.namespace_settings).to receive(:duo_availability).and_return(:default_on)
          allow(project_in_child.project_setting).to receive(:duo_features_enabled).and_return(false)
          allow(project_in_child.namespace.namespace_settings).to receive(:duo_availability).and_return(:default_on)
          allow(Rails.cache).to receive(:fetch).and_yield
        end

        it 'checks all ancestors and returns false' do
          expect(described_class.feature_available_for_project?(project: project_in_child)).to be_falsey
        end
      end
    end

    context 'with caching' do
      before do
        allow(described_class).to receive(:enabled?).and_return(true)
        allow(::Gitlab::CurrentSettings.current_application_settings)
          .to receive(:duo_availability).and_return(:default_on)
        allow(group.namespace_settings).to receive(:duo_availability).and_return(:default_on)
        allow(project.project_setting).to receive(:duo_features_enabled).and_return(false)
      end

      it 'caches the result' do
        expect(Rails.cache).to receive(:fetch).with(
          ["amazon_q_available", project.id, project.updated_at],
          expires_in: 1.hour
        ).and_return(true)

        expect(described_class.feature_available_for_project?(project: project)).to be_truthy
      end

      it 'uses the cached result on subsequent calls' do
        expect(Rails.cache).to receive(:fetch).once.and_return(true)

        2.times { described_class.feature_available_for_project?(project: project) }
      end
    end

    context 'with performance optimizations', :performance do
      let_it_be(:parent_group) { create(:group) }
      let_it_be(:child_group) { create(:group, parent: parent_group) }
      let_it_be(:project_in_child) { create(:project, group: child_group) }

      before do
        allow(described_class).to receive(:enabled?).and_return(true)
        allow(::Gitlab::CurrentSettings.current_application_settings)
          .to receive(:duo_availability).and_return(:default_on)
        allow(Rails.cache).to receive(:fetch).and_yield
      end

      it 'efficiently checks ancestors' do
        expect(child_group).to receive(:self_and_ancestors).once.and_call_original

        described_class.feature_available_for_project?(project: project_in_child)
      end
    end
  end


  describe '#enabled?' do
    context 'with args' do
      let(:namespace) { build(:project_namespace) }
      let(:user) { build(:user) }

      where(:feature_enabled, :connected, :result) do
        true     | true  | true
        true     | false | false
        false    | true  | false
        true     | false | false
      end

      with_them do
        before do
          allow(described_class).to receive_messages(
            feature_available?: feature_enabled,
            connected?: connected
          )
        end

        it { expect(described_class.enabled?).to eq(result) }
      end
    end
  end

  describe '#should_block_service_account?' do
    where(:availability, :expectation) do
      "default_on"  | false
      "default_off" | false
      "never_on"    | true
    end

    with_them do
      it { expect(described_class.should_block_service_account?(availability: availability)).to be(expectation) }
    end
  end

  describe '#ensure_service_account_blocked!' do
    let_it_be(:current_user) { create(:user, :admin) }
    let_it_be_with_reload(:service_account_normal) { create(:user, :service_account) }
    let_it_be_with_reload(:service_account_blocked) { create(:user, :service_account, :blocked) }
    let_it_be(:service_account_not_found) { Struct.new(:id).new(999999) }

    context 'with service_account set in application settings' do
      where(:service_account, :expected_service_class, :expected_status, :expected_message) do
        ref(:service_account_normal)     | ::Users::BlockService | true | nil
        ref(:service_account_blocked)    | nil | true | "Service account already blocked. Nothing to do."
      end

      with_them do
        before do
          Ai::Setting.instance.update!(amazon_q_service_account_user_id: service_account&.id)
        end

        it 'conditionally block the service account', :aggregate_failures do
          if expected_service_class
            expect_next_instance_of(expected_service_class, current_user) do |instance|
              expect(instance).to receive(:execute).with(service_account).and_call_original
            end
          end

          response = described_class.ensure_service_account_blocked!(current_user: current_user)

          expect(response.success?).to be(expected_status)
          expect(response.message).to be(expected_message)
        end
      end
    end

    context 'with service_account set as argument' do
      it 'conditionally blocks the given service account', :aggregate_failures do
        expect(service_account_normal.blocked?).to be(false)

        response = described_class.ensure_service_account_blocked!(
          current_user: current_user,
          service_account: service_account_normal
        )

        expect(response.success?).to be(true)
        expect(service_account_normal.blocked?).to be(true)
      end
    end
  end

  describe '#ensure_service_account_unblocked!' do
    let_it_be(:current_user) { create(:user, :admin) }
    let_it_be_with_reload(:service_account_normal) { create(:user, :service_account) }
    let_it_be_with_reload(:service_account_blocked) { create(:user, :service_account, :blocked) }

    context 'with service_account set in application settings' do
      where(:service_account, :expected_service_class, :expected_status, :expected_message) do
        ref(:service_account_normal)     | nil | true | "Service account already unblocked. Nothing to do."
        ref(:service_account_blocked)    | ::Users::UnblockService | true | nil
      end

      with_them do
        before do
          Ai::Setting.instance.update!(amazon_q_service_account_user_id: service_account&.id)
        end

        it 'conditionally block the service account', :aggregate_failures do
          if expected_service_class
            expect_next_instance_of(expected_service_class, current_user) do |instance|
              expect(instance).to receive(:execute).with(service_account).and_call_original
            end
          end

          response = described_class.ensure_service_account_unblocked!(current_user: current_user)

          expect(response.success?).to be(expected_status)
          expect(response.message).to be(expected_message)
        end
      end
    end

    context 'with service_account set as argument' do
      it 'conditionally blocks the given service account', :aggregate_failures do
        expect(service_account_blocked.blocked?).to be(true)

        response = described_class.ensure_service_account_unblocked!(
          current_user: current_user,
          service_account: service_account_blocked
        )

        expect(response.success?).to be(true)
        expect(service_account_blocked.blocked?).to be(false)
      end
    end
  end
end
      context 'with namespace settings overrides' do
        before do
          allow(described_class).to receive(:enabled?).and_return(true)
          allow(::Gitlab::CurrentSettings.current_application_settings)
            .to receive(:duo_availability).and_return(:default_on)
          allow(group.namespace_settings).to receive(:duo_availability).and_return(:default_on)
          allow(project.project_setting).to receive(:duo_features_enabled).and_return(true)
          allow(Rails.cache).to receive(:fetch).and_yield
        end

        it 'returns false when namespace settings are never_on' do
          allow(project.namespace.namespace_settings).to receive(:duo_availability).and_return(:never_on)
          expect(described_class.feature_available_for_project?(project: project)).to be_falsey
        end

        it 'returns false when namespace settings are default_off and project settings are not enabled' do
          allow(project.namespace.namespace_settings).to receive(:duo_availability).and_return(:default_off)
          allow(project.project_setting).to receive(:duo_features_enabled).and_return(false)
          expect(described_class.feature_available_for_project?(project: project)).to be_falsey
        end

        it 'returns true when namespace settings are default_off but project settings are enabled' do
          allow(project.namespace.namespace_settings).to receive(:duo_availability).and_return(:default_off)
          allow(project.project_setting).to receive(:duo_features_enabled).and_return(true)
          expect(described_class.feature_available_for_project?(project: project)).to be_truthy
        end
      end
