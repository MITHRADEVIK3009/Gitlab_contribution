# Cells

## Setting up cells locally

After setting up the main GDK instance, you can enable cells:

1. [Enable the HTTP router](#enabling-the-http-router)
1. Run `gdk config set cells.enabled true`
1. Run `gdk config set cells.instance_count 1`
1. Run `gdk cells up` to install the cell instance to the
   `gitlab-cells/cell-1` directory and bootstrap the standard services.

   Every time after you change `cells.instance_count` or `cells.instances`
   in your `gdk.yml`, run `gdk cells up` to set them up.
1. Run `gdk start` to start your main GDK instance.
1. Run `gdk cells start` to start all cell instances:

   ```shell
   ok: run: /path/to/gdk/gitlab-cells/cell-1/services/postgresql: (pid 16197) 1s, normally down
   ok: run: /path/to/gdk/gitlab-cells/cell-1/services/redis: (pid 16213) 0s, normally down
   ok: run: /path/to/gdk/gitlab-cells/cell-1/services/praefect: (pid 16234) 1s, normally down
   ok: run: /path/to/gdk/gitlab-cells/cell-1/services/praefect-gitaly-0: (pid 16235) 1s, normally down
   ok: run: /path/to/gdk/gitlab-cells/cell-1/services/gitlab-http-router: (pid 16243) 0s, normally down
   ok: run: /path/to/gdk/gitlab-cells/cell-1/services/gitlab-workhorse: (pid 16244) 0s, normally down
   ok: run: /path/to/gdk/gitlab-cells/cell-1/services/rails-background-jobs: (pid 16245) 0s, normally down
   ok: run: /path/to/gdk/gitlab-cells/cell-1/services/rails-web: (pid 16247) 0s, normally down
   ok: run: /path/to/gdk/gitlab-cells/cell-1/services/sshd: (pid 16246) 0s, normally down
   ok: run: /path/to/gdk/gitlab-cells/cell-1/services/vite: (pid 16248) 0s, normally down

   => GitLab available at http://127.0.0.1:12001.
   =>   - Ruby: ruby 3.2.3 (2024-01-18 revision 52bb2ac0a6) [arm64-darwin23].
   =>   - Node.js: v20.12.2.
   => The HTTP Router is available at http://127.0.0.1:12001.
   ```

To access the cell instance, you can now visit the URL that's shown in
your terminal in your browser.

### Adding a cell instance

After [setting up cells](#setting-up-cells-locally), you can add more cell
instances by increasing the `instance_count` in the configuration:

1. Run `gdk config set cells.instance_count 2` (or whatever
   `gdk config get cells.instance_count` returns plus 1)
1. Run `gdk cells up`
1. Run `gdk start` to start your main GDK instance
1. Run `gdk cells start` to start all cell instances

### Updating cells

To update all cell instances, use `gdk cells update`.

Your main GDK instance stays untouched by this. Run `gdk update` to
update it separately.

### Disabling cells

To temporarily disable cells without removing the cell instances from
your disk, follow these steps:

1. Run `gdk cells stop` to stop all cell instances
1. Run `gdk config set cells.enabled false`
1. Run `gdk cells up`
1. Optionally [disable the HTTP router](#enabling-the-http-router)

### Removing cells permanently

To completely remove all local cell instances:

1. Run `gdk cells stop`
1. Run `gdk config set cells.enabled false`
1. Run `gdk reconfigure`
1. Delete the `gitlab-cells` folder
1. Optionally [disable the HTTP router](#enabling-the-http-router)

## Enabling the HTTP router

The [HTTP router](https://gitlab.com/gitlab-org/cells/http-router) is enabled
by default in GDK.

It sits in front of Workhorse, and [NGINX](nginx.md) (if enabled).

Refer to <https://gitlab.com/gitlab-org/cells/http-router/-/blob/main/README.md> for details.

### Using the HTTP router

The router service supports HTTP and HTTPS.
`relative_url_root` is not supported.

By default, the HTTP router listens to the GDK port (which is by default
port `3000`). You can configure the router to use a distinct port with
the following commands:

```shell
gdk config set gitlab_http_router.use_distinct_port true
gdk config set gitlab_http_router.port 9393
```

#### Routing rules configuration

The Routing Service requires choosing a routing rule set. It supports three rule sets: `passthrough`, `firstcell`, and `session_prefix`, with `passthrough` being the default.

You can configure the router to use a different rule with the following commands:

```shell
gdk config set gitlab_http_router.gitlab_rules_config session_prefix
```

**note**: When using `session_prefix`, manual configuration of individual cells is required, including defining `session_cookie_token_prefix` and disabling the `unique_cookie_key_postfix` variable. For example:

```shell
gdk cells cell-1 config set gitlab.rails.session_store.session_cookie_token_prefix cell-1-
gdk cells cell-1 config set unique_cookie_key_postfix false
gdk cells cell-1 reconfigure
gdk cells cell-1 restart
```

If you have more than one cell, run the above command for each individual cell, using its respective ID. For example, for `cell-2`, the command would be:

```shell
gdk cells cell-2 config set gitlab.rails.session_store.session_cookie_token_prefix cell-2-
gdk cells cell-2 config set unique_cookie_key_postfix false
gdk cells cell-2 reconfigure
gdk cells cell-2 restart
```

Note that each time you run `gdk reconfigure`, the setup will break and will need to be manually reconfigured.

Refer to <https://gitlab.com/gitlab-org/cells/http-router/-/blob/main/docs/config.md#routing-rules> for details.

## Disabling the HTTP router

To disable the HTTP router:

```shell
gdk config set gitlab_http_router.enabled false
gdk reconfigure
gdk restart
```

## Enabling the Topology Service

### Configuring the Topology Service

You can configure the [Topology Service](https://gitlab.com/gitlab-org/cells/topology-service) to run locally in GDK.

To configure:

1. Run `gdk config set gitlab_topology_service.enabled true`
1. Run `gdk update`
1. Run `gdk start gitlab-topology-service`

### Configuring the GitLab Topology Service Client

In the GitLab Rails app, the topology service is configured in the `config/gitlab.yml` file using
the GDK setting `gitlab.topology_service`.

If `gitlab_topology_service.enabled` is `true` and thus the Topology Service is enabled, then the
GDK configuration setting `gitlab.topology_service.*` will point by default to the Topology Service.

You can override the settings under `gitlab.topology_service` to point them to another Topology
Service.

## Install another GDK to act as a cell using support/cells-add-secondary (deprecated)

The script `support/cells-add-secondary` was
[removed](https://gitlab.com/gitlab-org/gitlab-development-kit/-/merge_requests/3617)
in GitLab 17.0.

If you previously installed a GDK using this method, follow the instructions
below to clean up.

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
