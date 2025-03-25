---
title: OpenBao
---

OpenBao is backward compatible with Vault and can replace Vault without changing the existing setup. To avoid conflicts, disable Vault when enabling OpenBao.

## Important: Binary Location

GDK builds OpenBao from [an internal build system](https://gitlab.com/gitlab-org/govern/secrets-management/openbao-internal), which includes custom patches. The binary is located at `openbao/bin/bao` in your GDK directory.

To use the OpenBao CLI commands in steps below, you can either:

1. Add the binary to your PATH:

   ```shell
   # Add this to your .bashrc, .zshrc, or equivalent
   export PATH="/path/to/your/gdk/openbao/bin:$PATH"
   ```

1. Or use the full path for each command:

   ```shell
   ./openbao/bin/bao status
   ```

## Setup Instructions

You can configure the [OpenBao](https://openbao.org) to run locally in GDK.

To configure:

1. Set the `BAO_ADDR` variable in your environment

```shell
   export BAO_ADDR='http://gdk.test:8200'
```

1. Run `gdk config set openbao.enabled true`.
1. Run `gdk reconfigure`.
1. Run `rake openbao/config.hcl` to create a configuration file
1. Run `rake openbao/proxy_config.hcl` to create a proxy configuration file
1. Run `gdk start openbao`.
1. Run `gdk start openbao-proxy`.
1. Run `gdk bao configure` to unseal the vault

```shell
=> "✅ OpenBao has been unsealed successfully"
=> "The root token is: s.xxxxxxxxxxxxxxx"
```

1. Run `bao login` with root token from above (`gdk config get openbao.root_token`)
1. Run `bao auth enable approle`
1. Run `bao write auth/approle/role/project_secret_engines_manager token_policies=manage_projects_secret_engines`
1. Run `bao read -field=role_id auth/approle/role/project_secret_engines_manager/role-id > openbao/roleid`
1. Run `bao write -field=wrapping_token -f -wrap-ttl=1h auth/approle/role/project_secret_engines_manager/secret-id > openbao/secretid`
1. Run OpenBaoProxy with `gdk start openbao-proxy`
