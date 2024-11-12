# GitLab Docs in GDK

You can use the GDK to contribute GitLab documentation. The GDK can:

- Maintain a clone of the [`gitlab-docs`](https://gitlab.com/gitlab-org/gitlab-docs) repository
  for work on changes to that project.
- Preview changes made in the GDK-managed `gitlab/doc` directory.
- Run linting tasks that require `gitlab-docs`, including internal link and anchor checks.

If you want to contribute to GitLab documentation without using GDK, see
[Set up, preview, and update GitLab Docs site](https://gitlab.com/gitlab-org/gitlab-docs/-/blob/main/doc/setup.md).

## Enable GitLab Docs

To enable GDK to manage `gitlab-docs`:

1. Add the following to your [`gdk.yml` file](../configuration.md#gitlab-docs-settings):

   ```yaml
   gitlab_docs:
     enabled: true
   ```

   The default port is `3005` but this can be customized. For example:

   ```yaml
   gitlab_docs:
     enabled: true
     port: 4005
   ```

   By default, `gitlab-docs` is updated from the default project branch every time `gdk update` is
   run. This can be disabled:

   ```yaml
   gitlab_docs:
     enabled: true
     auto_update: false
   ```

1. Run `gdk update` to:
   - Clone `gitlab-docs` for the first time, or update an existing local copy.
   - Compile a published version of the contents of the `gitlab/doc` directory.
1. Start the `gitlab-docs` service:

   ```shell
   gdk start gitlab-docs
   ```

   Or all GDK services (including `gitlab-docs`):

   ```shell
   gdk start
   ```

1. Go to the local documentation URL to ensure the site loads correctly. Either:
   - The URL shown in the terminal, if you ran `gdk start`.
   - The URL given by the `hostname` and `port` of the following commands:

   ```shell
   gdk config get hostname
   gdk config get gitlab_docs
   ```

   If the site doesn't load correctly, `tail` the `gitlab-docs` logs:

   ```shell
   gdk tail gitlab-docs
   ```

## Run GitLab Docs under HTTPS

You can run the Docs site under HTTPS. Read more in the [NGINX howto](nginx.md).

## Make documentation changes

You can preview documentation changes as they would appear when published on
[GitLab Docs](https://docs.gitlab.com).

To make changes to GitLab documentation and preview them:

1. Start the `gitlab-docs` service and ensure you can preview the documentation site:

   ```shell
   gdk start gitlab-docs
   ```

1. Make the necessary changes to the files in `<path_to_gdk>/gitlab/doc`.
1. View the preview. You must restart the `gitlab-docs` service to recompile the published version of the documentation
   with the new changes:

   ```shell
   gdk restart gitlab-docs
   ```

   You can `tail` the `gitlab-docs` logs to see progress on rebuilding the documentation:

   ```shell
   gdk tail gitlab-docs
   ```

### Include more documentation

The full published documentation suite [includes additional documentation](https://docs.gitlab.com/ee/development/documentation/site_architecture/index.html)
from outside the [`gitlab` project](https://gitlab.com/gitlab-org/gitlab).

To be able to make and preview changes to the additional documentation:

1. Add the following to your [`gdk.yml`](../configuration.md#additional-projects-settings) as required:

   ```yaml
   gitlab_docs:
     enabled: true
   gitlab_runner:
     enabled: true
   omnibus_gitlab:
     enabled: true
   charts_gitlab:
     enabled: true
   gitlab_operator:
     enabled: true
   ```

1. Run `gdk update` to:
   - Clone the additional projects for the first time, or update existing local copies.
   - Compile a published version of the additional documentation.
1. Start the `gitlab-docs` service if not already running:

   ```shell
   gdk start gitlab-docs
   ```

NOTE:
`gitlab_runner` should not be confused with [`runner`](runner.md).

By default, the cloned repositories of the `gitlab_runner`, `omnibus_gitlab`, `charts_gitlab`, and `gitlab_operator`
components are:

- Updated automatically when you run `gdk update`. To disable this, set `auto_update: false` against
  whichever project to disable.
- Cloned using HTTPS. If you originally [cloned `gitlab` using SSH](../index.md#use-gdk-to-install-gitlab), you
  might want to set these cloned repositories to SSH also. To set these repositories to SSH:

  1. Go into each cloned repository and run `git remote -v` to review the current settings.
  1. To switch to SSH, run `git remote set-url <remote name> git@gitlab.com:gitlab-org/<project path>.git`.
     For example, to update your HTTPS-cloned `gitlab-runner` repository (with a `remote` called
     `origin`), run:

     ```shell
     cd <GDK root path>/gitlab-runner
     git remote set-url origin git@gitlab.com:gitlab-org/gitlab-runner.git
     ```

  1. Run `git remote -v` in each cloned repository to verify that you have successfully made the change from
     HTTPS to SSH.

### Check links

If you move or rename any sections within the documentation, you can verify your changes
don't break any links by running:

```shell
make gitlab-docs-check
```

This check requires:

- `gitlab_docs.enabled` is true.
- `enabled` is true for [all other projects](#include-more-documentation) that provide
  documentation.

### Troubleshooting

#### Stale published documentation

Sometimes the local published version of the documentation can fall out-of-date with the source
content. In these cases, you can remove the data structure `nanoc` uses to keep track of changes
with the following command:

```shell
make gitlab-docs-clean
```

This causes `nanoc` to rebuild all documentation on the next run.

#### Documentation from disabled projects appears in preview

Disabling [additional documentation projects](#include-more-documentation) doesn't remove them
from your file system and `nanoc` continues to use them as a source of documentation. When disabled,
the projects aren't updated so `nanoc` is using old commits to preview the data from those projects.

To ensure only enabled projects appear in the preview:

1. Disable any projects you don't want previewed.
1. Remove the cloned project directory from within GDK.

#### `No preset version installed` error for `markdownlint`

Sometimes the `./scripts/lint-doc.sh` script fails with an error similar to:

```shell
No preset version installed for command markdownlint
Please install a version by running one of the following:

asdf install nodejs 14.16.1
```

The cause is unknown but you can try reinstalling `markdownlint` and reshiming:

```shell
$ rm -f ~/.asdf/shims/markdownlint
$ make markdownlint-install

INFO: Installing markdownlint..
$ asdf reshim nodejs
```

## Preview documentation by using the `gitlab-docs-hugo` project

GDK supports locally previewing the GitLab documentation by using the
[`gitlab-docs-hugo` project](https://gitlab.com/gitlab-org/technical-writing-group/gitlab-docs-hugo) instead of the
`gitlab-docs` project.

### Enable and disable the `gitlab-docs-hugo` project in GDK

To enable previewing GitLab documentation by using the `gitlab-docs-hugo` project:

1. Enable the `gitlab-docs-hugo` integration:

   ```shell
   gdk config set gitlab_docs_hugo.enabled true
   ```

1. Reconfigure GDK:

   ```shell
   gdk reconfigure
   ```

To disable previewing GitLab documentation by using the `gitlab-docs-hugo` project:

1. Disable the `gitlab-docs-hugo` integration:

   ```shell
   gdk config set gitlab_docs_hugo.enabled false
   ```

1. Reconfigure GDK:

   ```shell
   gdk reconfigure
   ```

### Disable automatic updates

To avoid automatically updating the `gitlab-docs-hugo` checkout, run:

```shell
gdk config set gitlab_docs_hugo.auto_update false
```

### Configure a custom port

The default port is `1313` but this can be customized:

```shell
gdk config set gitlab_docs_hugo.port 1314
```

### Run migration scripts

While the `gitlab-docs-hugo` project is under initial development, you can't preview the GitLab documentation
without running migration scripts. These migration scripts make many changes to the documentation source files that
leave checkouts of the documentation with a lot of changes.

Therefore, by default, the `gitlab-docs-hugo` project in GDK doesn't include all the documentation. Instead, the GitLab
documentation site landing page is shown but links to other documentation don't work. However, GDK can run these
migration scripts so that you can fully preview the GitLab documentation by using the `gitlab-docs-hugo` project.

You should only run these migration scripts if you understand what changes they make. For more information, see
[Documentation post-processing](https://gitlab.com/gitlab-org/technical-writing-group/gitlab-docs-hugo/-/blob/main/doc/post-processing.md).

To allow GDK to run these migration scripts, run:

```shell
gdk config set gitlab_docs_hugo.run_migration_scripts true
```

To stop GDK from running these migrations scripts, run:

```shell
gdk config set gitlab_docs_hugo.run_migration_scripts false
```

To observe the progress of the migrations scripts as they progress, run:

```shell
gdk tail gitlab-docs-hugo
```
