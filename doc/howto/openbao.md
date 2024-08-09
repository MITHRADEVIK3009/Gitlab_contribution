# OpenBao

OpenBao is backward compatible with Vault and can replace Vault without changing the existing setup. To avoid conflicts, disable Vault when enabling OpenBao.

You can configure the [OpenBao](https://openbao.org) to run locally in GDK.

To configure:

1. Set the `BAO_ADDR` variable in your environment

```shell
   export BAO_ADDR='http://gdk.test:8200'
```

1. Run `gdk config set openbao.enabled true`.
1. Run `gdk reconfigure`.
1. Run `rake openbao/config.hcl` to create a configuration file
1. Run `gdk start openbao`.
1. Run `rake openbao:configure` to unseal the vault

```shell
=> "✅ OpenBao has been unsealed successfully"
=> "The root token is: s.xxxxxxxxxxxxxxx"
```

1. Set the `BAO_TOKEN` variable in your environment to use the `bao` binary

```shell
export BAO_TOKEN=s.xxxxxxxx
```
