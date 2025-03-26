---
title: Zoekt
---

GitLab Enterprise Edition has a [Zoekt](https://github.com/sourcegraph/zoekt)
integration, which you can enable in your development environment.

## Installation

### Enable Zoekt in the GDK

The default version of Zoekt is automatically downloaded into your GDK root under `/zoekt`.
The default version of GitLab Zoekt Indexer is automatically downloaded into your GDK root under `/gitlab-zoekt-indexer`.

To enable the service and run it as part of `gdk start`:

1. Run `gdk config set zoekt.enabled true`.
1. Run `gdk reconfigure`.
1. Run `gdk start` which now starts 6 Zoekt servers:
   - `gitlab-zoekt-indexer` for test.
   - `gitlab-zoekt-indexer-1` for development.
   - `gitlab-zoekt-indexer-2` for development.
   - `zoekt-webserver` for test.
   - `zoekt-webserver-1` for development.
   - `zoekt-webserver-2` for development.

### Configure Zoekt in development

In order to enable Zoekt for the entire instance:

1. On the left sidebar, at the bottom, select **Admin**.
1. Select **Settings > Search**.
1. Expand **Exact code search configuration**.
1. Select the **Enable indexing**,  **Enable searching**, and **Index root namespaces automatically** checkboxes.
1. Select **Save changes**.

You can monitor the indexing progress via `bin/rails "gitlab:zoekt:info[10]"`. When you see that replicas and indices are ready, you can perform the searches.

Now, if you create a new public project in any of the namespaces (for example, `flightjs`) or update
any existing public project, it is indexed in Zoekt. Code searches within these projects are served by Zoekt.

Group-level searches are also served by Zoekt.

### Switch to a different version of Zoekt

The default Zoekt version is defined in [`lib/gdk/config.rb`](https://gitlab.com/gitlab-org/gitlab-development-kit/-/blob/main/lib/gdk/config.rb).

You can change this by setting `repo` and/or `version`:

```shell
   gdk config set zoekt.repo https://github.com/MyFork/zoekt.git
   gdk config set zoekt.version v1.2.3
```

Here, `repo` is any valid repository URL that can be cloned, and
`version` is any valid ref that can be checked out.

### Switch to a different version of GitLab Zoekt Indexer

The default GitLab Zoekt Indexer version is defined in [`lib/gdk/config.rb`](https://gitlab.com/gitlab-org/gitlab-development-kit/-/blob/main/lib/gdk/config.rb).

To change this, set `indexer_version`:

```shell
   gdk config set zoekt.indexer_version v1.2.3
```

`indexer_version` is any valid ref that can be checked out.

### Test changes to Zoekt setup instructions without changing the development environment

To configure Zoekt in an environment without changing any of the settings
for your current environment, use [GDK-in-a-box](https://docs.gitlab.com/development/contributing/first_contribution/configure-dev-env-gdk-in-a-box/).

Before testing this, you must [configure a developer license in your GDK](https://gitlab.com/gitlab-org/gitlab-development-kit/-/tree/main/doc?ref_type=heads#configure-developer-license-in-gdk).

## Troubleshooting

### No preset version installed for command go

If you get this error during installation, execute the provided command
to install the correct version of Go:

```plaintext
No preset version installed for command go
Please install a version by running one of the following:
```

We cannot use the same Go version we use for other tools because the supported
version is controlled by Zoekt.
