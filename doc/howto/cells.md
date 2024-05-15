# Cells

## Running with Cells services

The Cells services are under active development.

Please refer to <https://gitlab.com/gitlab-org/cells/http-router/-/blob/main/README.md> for more information.

### Enabling the HTTP router

You can configure the [HTTP router](https://gitlab.com/gitlab-org/cells/http-router)
to run locally in GDK.

To configure:

1. Set up a [local interface](local_network.md#local-interface)
1. Run `gdk config set gitlab_http_router.enabled true`
1. Run `gdk update`
1. Run `gdk start gitlab-http-router`

Note that the router currently only runs as a HTTP service, and HTTPS is not
currently supported.
See the [related issue](https://gitlab.com/gitlab-org/gitlab/-/issues/461913).
`relative_url_root` is also not supported.

## Install another GDK to act as a cell (deprecated)

:warning: This method is now deprecated.

To install another GDK to act as a cell:

1. Until [issue 412280](https://gitlab.com/gitlab-org/gitlab/-/issues/412280)
   is resolved, in `.bash_profile` or `.zshrc`, set the
   `GITLAB_VALIDATE_DATABASE_CONFIG` environment variable:

   ```shell
   export GITLAB_VALIDATE_DATABASE_CONFIG=0
   ```

1. Clone the GDK into a second directory adjacent to your existing GDK:

   ```shell
   cd ../
   git clone https://gitlab.com/gitlab-org/gitlab-development-kit.git gdk2
   ```

1. Change the directory to your existing GDK:

   ```shell
   cd gdk
   ```

1. Run this script:

   ```shell
   ./support/cells-add-secondary --secondary_port 3001 --primary . ../gdk2
   ```

1. To bump the IDs of cell-local tables, in the `gdk2/gitlab` directory, run the following `rake` task:

   ```shell
   cd ../gdk2/gitlab
   bundle exec rake gitlab:db:cells:bump_cell_sequences\[10000\]
   ```

The new GDK is available at `http://127.0.0.1:3001`.

The new GDK might serve errors due to
[issue 1893](https://gitlab.com/gitlab-org/gitlab-development-kit/-/issues/1893).
If this happens, you need to stop `webpack`:

```shell
gdk stop webpack
```

### `gdk.test` configuration

If you use [`gdk.test:3000`](gdk.test:3000) to log into your GDK instance, you need to [configure the second cell to use `gdk.test`](local_network.md#local-interface) as well.

### Clean up the installation

To clean up the installation and remove the second cell:

1. Go to the directory of the second GDK. In this example, the directory is named `gdk2`.

   ```shell
   cd ../gdk2
   ```

1. Stop the GDK for the second cell:

   ```shell
   gdk stop
   ```

1. Optional. Remove the second GDK directory:

   ```shell
   cd ..
   rm -rf gdk2
   ```
