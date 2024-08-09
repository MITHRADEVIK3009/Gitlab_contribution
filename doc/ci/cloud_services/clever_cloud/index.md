---
stage: Deploy
group: Environments
info: To determine the technical writer assigned to the Stage/Group associated with this page, see https://handbook.gitlab.com/handbook/product/ux/technical-writing/#assignments
---

# Use GitLab CI/CD to deploy to Clever Cloud

DETAILS:
**Tier:** Free, Premium, Ultimate
**Offering:** GitLab.com, Self-managed, GitLab Dedicated

You can deploy an application to Clever Cloud by using GitLab CI/CD.

## Prerequisites

- A [Clever Cloud](https://www.clever-cloud.com) account.
  Sign in with an existing Clever Cloud account or create a new one.

### Repository configuration

Your repository must contain at least the following variables to use Clever Cloud CLI:

- `CLEVER_TOKEN`
- `CLEVER_SECRET`

Find it in your machine, usually in `~/.config/clever-cloud/clever-tools.json`, after installing [Clever Tools](https://github.com/CleverCloud/clever-tools/).

⚠️ `CLEVER_TOKEN` and `CLEVER_SECRET` expire after one year. Make sure to set a reminder to inject the new ones to avoid breaking your pipelines.

## Use the Components Catalog

Clever Cloud provide components to deploy from GitLab cloud, a GitLab self-managed instance, or [Heptapod](https://developers.clever-cloud.com/doc/addons/heptapod/). Find components in [GitLab Components Catalog](https://gitlab.com/explore/catalog/CleverCloud/clever-cloud-pipeline) to build a modular pipeline for your project.

To use a component, add this snippet to your `.gitlab-ci.yml` file:

```yaml
include:
  - component: $CI_SERVER_HOST/<CI_PROJECT_PATH>/<component-name>@~latest
```

### GitLab pipeline example

For example, to deploy any commit on your production app, use:

```yaml
include:
  - component: $CI_SERVER_HOST/<CI_PROJECT_PATH>/deploy-to-prod@~latest
```

This assumes you have a running app on Clever Cloud. Any commit on your default branch (`main`, `master` or other name) triggers a deployment for this app. [Inject the following variables in your GitLab repository settings](../../variables/index.md#for-a-project):

- `APP_ID`: Find it at the top right in [Clever Cloud Console](https://console.clevercloud.com), in your application tab.
- `CLEVER_TOKEN` and `CLEVER_SECRET`

### `<CI_PROJECT_PATH>` configuration

In the project you want to deploy, replace `<CI_PROJECT_PATH>` with the actual path of the components, otherwise this variable fetches your project current path (which doesn't host the CI/CD components). Depending on your platform, path can be different.

#### On GitLab

```yaml
- component: $CI_SERVER_HOST/CleverCloud/clever-cloud-pipeline/deploy-to-prod@~latest
```

#### On your self-managed GitLab instance

```yaml
- component: $CI_SERVER_HOST/<group>/<project>/deploy-to-prod@~latest
```

### Deploy from a self-managed GitLab instance

You can use pipeline components to deploy from a self-managed GitLab instance, by including it as a project and mirroring the pipeline repository. Follow [GitLab documentation](../../components/index.md#use-a-gitlabcom-component-in-a-self-managed-instance) to get full instructions.

## Troubleshooting

If you encounter troubles or bugs using the GitLab component, feel free to open an issue [on the repository](https://gitlab.com/CleverCloud/clever-cloud-pipeline/-/issues/new).
