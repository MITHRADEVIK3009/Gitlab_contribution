# Migrate to `mise` for dependency management

You can use [`mise`](https://mise.jdx.dev) instead of [`asdf`](https://asdf-vm.com) for GDK dependency management.
You should use one or the other, but not both at the same time.

Most existing GDK installations use `asdf`, which is the default. To migrate from `asdf` to `mise` (replace references
to `$GDK_ROOT` with the directory GDK is located):

1. Opt out of `asdf`:

   ```shell
   gdk config set asdf.opt_out true
   ```

1. Enable `mise` support:

   ```shell
   gdk config set mise.enabled true
   ```

1. Create local `lefthook` hooks to ensure that `mise` can install the current versions of dependencies:

   ```shell
   cat << EOF >> $GDK_ROOT/lefthook-local.yml
   # For git pulls
   post-merge:
     follow: true
     commands:
       mise-install:
         run: mise plugins update ruby; mise install

   # When switching branches
   post-checkout:
     follow: true
     commands:
       mise-install:
         run: mise plugins update ruby; mise install
   EOF
   ```

1. Install the new local hooks:

   ```shell
   (cd $GDK_ROOT && lefthook install)
   ```

1. [Install `mise`](https://mise.jdx.dev/getting-started.html#_1-install-mise-cli).
1. Reconfigure your shell (<https://mise.jdx.dev/faq.html#how-do-i-migrate-from-asdf>):

   ```shell
   eval "$(mise activate [bash|zsh|<other_shell>])" # For example, `eval "$(mise activate zsh)"`

   eval "$(mise hook-env)"
   ```

1. Install the current dependencies in the `mise` cache:

   ```shell
   (cd $GDK_ROOT/gitlab && mise install)
   ```

1. Re-bootstrap GDK:

   ```shell
   cd $GDK_ROOT
   rm .cache/.gdk_bootstrapped
   make bootstrap
   ```

1. Reconfigure and update GDK. This time, `mise` is used to install the dependencies and `asdf` is not required
   anymore.

   ```shell
   (cd $GDK_ROOT && gdk reconfigure && gdk update)
   ```

1. (Optional) [Uninstall asdf](https://asdf-vm.com/manage/core.html#uninstall).

## Troubleshooting

If you encounter problems with mise, see [the troubleshooting page](../troubleshooting/mise.md).
