# frozen_string_literal: true

require 'spec_helper'

RSpec.describe GDK::OpenBao do
  let(:mock_shellout) { instance_double(Shellout, run: output) }

  subject(:open_bao) { described_class.new }

  before do
    allow(Shellout).to receive(:new).and_return(mock_shellout)
    allow(mock_shellout).to receive(:run)
    allow(mock_shellout).to receive(:execute)
    allow(GDK::Output).to receive(:puts)
    allow(GDK::Output).to receive(:success)
  end

  describe '#configure' do
    subject(:configure) { open_bao.configure }

    it 'calls the necessary methods in order' do
      expect(open_bao).to receive(:initialize_server).ordered
      expect(open_bao).to receive(:set_unseal_keys).ordered
      expect(open_bao).to receive(:set_root_token).ordered
      expect(open_bao).to receive(:unseal_vault).ordered

      configure
    end
  end

  describe '#initialize_server' do
    subject(:initialize_server) { open_bao.initialize_server }

    context 'when vault is not initialized' do
      before do
        allow(open_bao).to receive(:vault_already_initialized?).and_return(false)
      end

      it 'initializes the server' do
        expect_shellout('bao operator init')

        initialize_server
      end
    end

    context 'when vault is already initialized' do
      before do
        allow(open_bao).to receive(:vault_already_initialized?).and_return(true)
      end

      it 'does not initialize the server' do
        expect(Shellout).not_to receive(:new).with('bao operator init')

        initialize_server
      end
    end
  end

  describe '#unseal_vault' do
    let(:keys) { %w[key1 key2 key3 key4 key5] }

    subject(:unseal_vault) { open_bao.unseal_vault(keys) }

    context 'when vault is sealed' do
      before do
        allow(open_bao).to receive(:vault_sealed?).and_return(true)
      end

      it 'unseals the vault with the first 3 keys' do
        expect_shellout('bao operator unseal key1')
        expect_shellout('bao operator unseal key2')
        expect_shellout('bao operator unseal key3')

        expect(GDK::Output).to receive(:success).with('OpenBao has been unsealed successfully')

        unseal_vault
      end
    end

    context 'when vault is already unsealed' do
      before do
        allow(open_bao).to receive(:vault_sealed?).and_return(false)
      end

      it 'does not unseal the vault' do
        expect(open_bao).not_to receive(:shellout)
        expect(GDK::Output).to receive(:puts).with('OpenBao is already unsealed')

        unseal_vault
      end
    end
  end

  describe '#set_unseal_keys' do
    subject(:set_unseal_keys) { open_bao.set_unseal_keys }

    context 'when init_output is present' do
      let(:init_output) { "Unseal Key 1: key1\nUnseal Key 2: key2\n" }

      before do
        allow(open_bao).to receive(:init_output).and_return(init_output)
        allow(GDK.config).to receive(:bury!)
        allow(GDK.config).to receive(:save_yaml!)
      end

      it 'sets the unseal keys from init_output' do
        set_unseal_keys

        expect(open_bao.instance_variable_get(:@keys)).to eq(%w[key1 key2])
      end

      it 'saves the keys to the config' do
        expect(GDK.config).to receive(:bury!).with('openbao.unseal_keys', %w[key1 key2])
        expect(GDK.config).to receive(:save_yaml!)

        set_unseal_keys
      end
    end

    context 'when init_output is not present' do
      before do
        allow(open_bao).to receive(:init_output).and_return(nil)
        allow(GDK.config).to receive_message_chain(:openbao, :unseal_keys).and_return(%w[key1 key2])
      end

      it 'sets the unseal keys from the config' do
        set_unseal_keys

        expect(open_bao.instance_variable_get(:@keys)).to eq(%w[key1 key2])
      end
    end
  end

  describe '#set_root_token' do
    subject(:set_root_token) { open_bao.set_root_token }

    context 'when init_output is present' do
      let(:init_output) { "Initial Root Token: root_token_123\n" }

      before do
        allow(open_bao).to receive(:init_output).and_return(init_output)
        allow(GDK.config).to receive(:bury!)
        allow(GDK.config).to receive(:save_yaml!)
      end

      it 'sets the root token from init_output' do
        set_root_token

        expect(open_bao.instance_variable_get(:@root_token)).to eq('root_token_123')
      end

      it 'saves the root token to the config' do
        expect(GDK.config).to receive(:bury!).with('openbao.root_token', 'root_token_123')
        expect(GDK.config).to receive(:save_yaml!)

        set_root_token
      end

      it 'outputs the root token' do
        expect(GDK::Output).to receive(:puts).with('The root token is: root_token_123')

        set_root_token
      end
    end

    context 'when init_output is not present' do
      before do
        allow(open_bao).to receive(:init_output).and_return(nil)
        allow(GDK.config).to receive_message_chain(:openbao, :root_token).and_return('config_root_token')
      end

      it 'sets the root token from the config' do
        set_root_token

        expect(open_bao.instance_variable_get(:@root_token)).to eq('config_root_token')
      end

      it 'outputs the root token' do
        expect(GDK::Output).to receive(:puts).with('The root token is: config_root_token')

        set_root_token
      end
    end
  end

  private

  def expect_shellout(cmd, output: '')
    sh = instance_double(Shellout, run: output, execute: output)
    expect(Shellout).to receive(:new).with(cmd).and_return(sh)
  end
end
