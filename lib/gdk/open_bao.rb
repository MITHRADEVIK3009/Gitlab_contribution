# frozen_string_literal: true

module GDK
  # This class configures OpenBao dev server secrets persistence for GitLab
  class OpenBao
    KEYS_REGEX = /Unseal Key \d: (.+)/
    ROOT_TOKEN_REGEX = /Initial Root Token: (.+)/

    def initialize
      @keys = nil
      @root_token = nil
      @init_output = nil
    end

    def execute
      initialize_server
      set_unseal_keys
      set_root_token
      unseal_vault(keys)
    end

    private

    attr_reader :init_output, :keys, :root_token

    def initialize_server
      return if vault_already_initialized?

      cmd = 'bao operator init'
      @init_output = Shellout.new(cmd).run
    end

    def unseal_vault(keys)
      return GDK::Output.puts("OpenBao is already unsealed") unless vault_sealed?

      keys.first(3).each do |key|
        shellout("bao operator unseal #{key}")
      end

      GDK::Output.success('OpenBao has been unsealed successfully')
    end

    def vault_sealed?
      cmd = "bao status | grep 'Sealed' | awk '{print $2}'"

      Shellout.new(cmd).run == 'true'
    end

    def vault_already_initialized?
      cmd = "bao operator init -status"

      Shellout.new(cmd).run == "Vault is initialized"
    end

    def shellout(*args)
      Shellout.new(*args).execute(display_output: false)
    end

    def set_unseal_keys
      if init_output
        @keys = init_output.scan(KEYS_REGEX).flatten

        GDK.config.bury!('openbao.unseal_keys', keys)
        GDK.config.save_yaml!
      else
        @keys = GDK.config.openbao.unseal_keys
      end
    end

    def set_root_token
      if init_output
        @root_token = init_output.match(ROOT_TOKEN_REGEX)&.[](1)

        GDK.config.bury!('openbao.root_token', root_token)
        GDK.config.save_yaml!
      else
        @root_token = GDK.config.openbao.root_token
      end

      GDK::Output.puts("The root token is: #{root_token}")
    end
  end
end
