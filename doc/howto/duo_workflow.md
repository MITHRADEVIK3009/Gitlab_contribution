# Duo Workflow

## Duo Workflow Service

To enable the Duo Workflow Service as part of `gdk start`:

1. Create an [Anthropic API key](https://docs.anthropic.com/en/api/getting-started#accessing-the-api).
1. Enable the Duo workflow service:

   ```shell
   gdk config set duo_workflow.enabled true
   gdk config set duo_workflow.anthropic_api_key <YOUR-ANTHROPIC-API-KEY>
   gdk reconfigure
   gdk restart duo-workflow-service rails
   ```

In addition to starting `duo-workflow-service` it also configures your GitLab
instance to use this locally running instance.

### Optional: Run a different branch of Duo Workflow Service

The
[`duo-workflow-service` repository](https://gitlab.com/gitlab-org/duo-workflow/duo-workflow-service)
is
cloned into `<gdk-dir>/duo-workflow-service`. You can run a specific branch by
configuring GDK:

```shell
gdk config set duo_workflow.service_version <my-branch-or-sha>
gdk reconfigure
```
