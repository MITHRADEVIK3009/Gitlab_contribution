# OpenBao

OpenBao is backward compatible with Vault and can replace Vault without changing the existing setup. To avoid conflicts, disable Vault when enabling OpenBao.

You can configure the [OpenBao](https://openbao.org) to run locally in GDK.

To configure:

1. Run `gdk config set openbao.enabled true`.
1. Run `gdk reconfigure`.
1. Run `gdk start openbao`.
