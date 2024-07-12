# Cells

## Setting up cells locally

After setting up the main GDK instance, you can enable cells:

1. [Enable the HTTP router](#enabling-the-http-router)
1. Run `gdk config set cells.enabled true`
1. Run `gdk config set cells.instance_count 1`
1. Run `gdk cells up`
1. Run `gdk start`
1. Run `gdk cells start`

You can now visit `http://$(gdk config get hostname):$(gdk config get port)`
in your browser.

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

Refer to <https://gitlab.com/gitlab-org/cells/http-router/-/blob/main/README.md> for details.

You can configure the [HTTP router](https://gitlab.com/gitlab-org/cells/http-router)
to run locally in GDK. It sits in front of Workhorse, and NGINX (if
enabled).

To enable the router:

### Using the HTTP router

The [HTTP router](https://gitlab.com/gitlab-org/cells/http-router) is now enabled by default in GDK, and can be
disabled if needed.
The HTTP router sits in front of Workhorse, and NGINX (if enabled).

To disable:

1. Run `gdk config set gitlab_http_router.enabled false`
1. Run `gdk reconfigure`
1. Run `gdk restart`

The router service currently supports HTTP and HTTPS.
`relative_url_root` is not supported.

By default, the HTTP router listens to the GDK port (which is by default
port `3000`). You can configure the router to use a distinct port with
the following commands:

```shell
gdk config set gitlab_http_router.use_distinct_port true
gdk config set gitlab_http_router.port 9393
```

## Enabling the Topology Service

You can configure the [Topology Service](https://gitlab.com/gitlab-org/cells/topology-service) to run locally in GDK.

To configure:

1. Run `gdk config set gitlab_topology_service.enabled true`
1. Run `gdk update`
1. Run `gdk start gitlab-topology-service`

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
