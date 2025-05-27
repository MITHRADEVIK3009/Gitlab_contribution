---
title: Duo Workflow
---

## Prerequisites

1. Set up [AI Gateway](gitlab_ai_gateway.md) locally.
   1. When you run the setup script, ensure you select SaaS mode; Duo Workflow is only available for GitLab.com

1. Create an Ultimate group and project with experimental features and GitLab Duo turned on by running the following [Rake task](https://docs.gitlab.com/ee/development/ai_features) in your GitLab repository directory:

   ```shell
   cd gitlab
   GITLAB_SIMULATE_SAAS=1 bundle exec 'rake gitlab:duo:setup'
   ```

1. For Remote Execution, set up and configure a [CI runner](runner.md#executing-a-runner-from-within-docker).

## Configure Duo Workflow components

1. In the root of your `<gdk-dir>` enable `duo_workflow` and configure your GitLab instance to use this locally running instance:

   ```shell
   gdk config set duo_workflow.enabled true
   gdk reconfigure
   gdk restart duo-workflow-service rails
   ```

   The source code of Duo Workflow Service is located at `<gdk-dir>/gitlab-ai-gateway/duo_workflow_service`.

1. Clone the Ultimate, Duo-enabled project in VS Code.
   1. The project added by the `gitlab:duo:setup` script is located at `$GDK_BASE_URL/gitlab-duo/test`.
   1. Tip 1: to avoid issues related to switching between GitLab.com and GDK
      auth in VS Code, create a new [VS Code profile](https://code.visualstudio.com/docs/configure/profiles) and log into
      the GitLab Workflow extension at the GDK URL in the new profile.
   1. Tip 2: When you authenticate the GitLab extension in VS Code by running `>Gitlab: Authenticate` in the
      [command palette](https://code.visualstudio.com/docs/getstarted/userinterface#:~:text=VS%20Code%20is%20equally%20accessible,for%20the%20most%20common%20operations.), the GDK URL automatically populates with `https`. If you aren't running GDK with SSL, select "Manually enter instance URL" and enter your GDK URL.

## Optional: Run a different branch of Duo Workflow Service

See [Run a different branch of AI Gateway and Duo Workflow Service](gitlab_ai_gateway.md#optional-run-a-different-branch-of-ai-gateway-and-duo-workflow-service).

## Optional: Run a different branch of Duo Workflow Executor

The [`duo-workflow-executor` repository](https://gitlab.com/gitlab-org/duo-workflow/duo-workflow-executor) is
cloned into `<gdk-dir>/duo-workflow-executor` and compiled every time you run
`gdk reconfigure`. The binary is placed in `<gdk-dir>/gitlab/public/assets` and
served up by your local GitLab instance.

To change the version used:

1. Edit the `<gdk-dir>/gitlab/DUO_WORKFLOW_EXECUTOR_VERSION` with a valid SHA in the repository.
1. Recompile the binary:

   ```shell
   gdk reconfigure
   ```

## Optional: Configure LLM Cache

LLMs are slow and expensive. If you are doing lots of repetitive development
with Duo Workflow you may wish to enable
[LLM caching](https://gitlab.com/gitlab-org/duo-workflow/duo-workflow-service#llm-caching)
to speed up iteration and save money. To enable the cache:

```shell
gdk config set duo_workflow.llm_cache true
gdk reconfigure
gdk restart duo-workflow-service rails
```
