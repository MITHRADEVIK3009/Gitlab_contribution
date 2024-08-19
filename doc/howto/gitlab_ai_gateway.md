# GitLab AI Gateway

Configure the [GitLab AI Gateway](https://gitlab.com/gitlab-org/modelops/applied-ml/code-suggestions/ai-assist)
to run locally in GDK.

This installation method is a simpler alternative to
[manually cloning, installing, and running the AI Gateway locally](https://gitlab.com/gitlab-org/modelops/applied-ml/code-suggestions/ai-assist#how-to-run-the-server-locally).

## Prerequisites

- Access to [Google Cloud](#set-up-google-cloud-platform-in-ai-gateway).
- Access to [Anthropic API](#set-up-anthropic-in-the-ai-gateway).
- AI Gateway [tool dependencies](https://gitlab.com/gitlab-org/modelops/applied-ml/code-suggestions/ai-assist/-/blob/main/.tool-versions).

## Set up the AI Gateway

1. From your GDK root directory, run `rake setup_ai_gateway` and follow the prompts.

   This Rake task:
   - Prompts for your Anthropic API key.
   - Sets your Anthropic API key as an environment variable.
   - Asks if you want to enable logging.
   - Asks if you want to enable hot reloading.
   - Sets your GitLab instance to SaaS mode.
   - Signs in to your Google Cloud CLI.
   - Installs the GitLab AI Gateway directory as `<GDK root>/gitlab-ai-gateway`.

   NOTE:
   If you update steps or documentation for setting up AI Gateway, check and update this Rake task as well if necessary.

   You can watch the status of the service by running `gdk tail gitlab-ai-gateway`.
1. Set the `AI_GATEWAY_URL` environment variable in your `<GDK-root>/env.runit` file.

   The AI Gateway URL is required for ALL installations.

   ```shell
   export AI_GATEWAY_URL=URL
   ```

   To check if your monolith is using the correct URL after restarting, visit `http://<your-gdk-url>/help/instance_configuration#ai_gateway_url`.

1. Go to the [OpenAPI playground in AI Gateway](http://localhost:5052/docs)
   to verify that the GitLab AI Gateway started.

   Alternatively, you can run `gdk start gitlab-ai-gateway` to run the AI Gateway only. This is the primary way to develop and debug features in AI Gateway.

   If you are running a self-managed instance and intend to use self-hosted models, ensure you have the following environment variables configured in your `<GDK-root>/env.runit` file:

      ```shell
      export GITLAB_SIMULATE_SAAS=0
      export CLOUD_CONNECTOR_SELF_SIGN_TOKENS=1 # Avoid setting up CDot for receiving a token for Cloud Connector features (e.g., air-gapped customers)
      ```

1. Continue with the instructions for setting up GitLab Duo features to [set up an Ultimate license for your GDK](https://docs.gitlab.com/ee/development/ai_features/index.html#required-setup-licenses-in-gitlab-rails).

## Appendices

### Set up AI Gateway endpoint in GitLab-Rails

You must tell your local GitLab instance to talk to your local AI
Gateway. Otherwise, your instance tries to talk to the production AI Gateway
at `cloud.gitlab.com`, which results in an authentication error.

If you ran the `rake setup_ai_gateway` command, the GitLab AI Gateway is set to point to the local GitLab instance already at `localhost:5052/docs`.

```shell
# <GDK-root>/gitlab-ai-gateway/.env

AIGW_FASTAPI__API_HOST=0.0.0.0
AIGW_FASTAPI__API_PORT=5052
```

You can also point the AI Gateway to a different URL by updating the [application settings file](https://gitlab.com/gitlab-org/modelops/applied-ml/code-suggestions/ai-assist/-/blob/main/docs/application_settings.md).

To check if your GDK repo is using the correct AI Gateway, go to `http://<your-gdk-url>/help/instance_configuration#ai_gateway_url`.

### Set up Google Cloud Platform in AI Gateway

If you do not set up Google Cloud Platform (GCP) correctly, you might not be able to boot AI Gateway because AI Gateway checks the GCP credentials and access at boot time.

To set up GCP, you can do either of the following:

- Use the existing project.
- Create a sandbox project.

#### Use the existing project

You can use the existing `ai-enablement-dev-69497ba7` Google Cloud project.

You should use this project:

- Because it has Vertex APIs and Vertex AI Search already enabled.
- If you are a GitLab team member. Members from the Engineering and Product divisions
  should already have access to this project.

To check if you have access to this existing project, go to the [Google Cloud console](https://console.cloud.google.com).

If you do not have access, complete the [GCP access request template](https://gitlab.com/gitlab-com/it/infra/issue-tracker/-/issues/new?issuable_template=gcp_group_account_iam_update_request).

#### Create a sandbox Google Cloud project

Prerequisites:

- Install the [`gcloud` CLI](https://cloud.google.com/sdk/docs/install).
- Optional. If you use [`asdf`](https://asdf-vm.com/) for runtime version
  management, install `gcloud` with the [`asdf gcloud` plugin](https://github.com/jthegedus/asdf-gcloud).

To create a sandbox Google Cloud project:

1. Authenticate locally with Google Cloud using [`gcloud auth application-default login`](https://cloud.google.com/sdk/gcloud/reference/auth/application-default/login).
1. Update the [application settings file](https://gitlab.com/gitlab-org/modelops/applied-ml/code-suggestions/ai-assist/-/blob/main/docs/application_settings.md) in AI Gateway:

   ```shell
   # <GDK-root>/gitlab-ai-gateway/.env

   # PROJECT_ID = "ai-enablement-dev-69497ba7" for GitLab team members with access
   # to the shared project. This should be set by default

   # PROJECT_ID = "your-google-cloud-project-name" for those with their own sandbox
   # Google Cloud project.

   AIGW_GOOGLE_CLOUD_PLATFORM__PROJECT='PROJECT_ID'
   ```

1. [Create a sandbox project](https://handbook.gitlab.com/handbook/infrastructure-standards/#individual-environment).

If you are using an individual Google Cloud project, because some of the [GitLab Duo features](https://docs.gitlab.com/ee/user/gitlab_duo/) use the Vertex AI API, you might also have to enable the Vertex AI API:

   1. Go to the [Google Cloud welcome page](https://console.cloud.google.com/welcome).
   1. Choose your project (for example: `jdoe-5d23dpe`).
   1. Select **APIs & Services > Enabled APIs & services**.
   1. Select **Enable APIs and Services**.
   1. Search for `Vertex AI API`.
   1. Select **Vertex AI API**, then select **Enable**.
   1. Authenticate locally with Google Cloud:
      - Use the [`gcloud auth application-default login`](https://cloud.google.com/sdk/gcloud/reference/auth/application-default/login)
      command if your Application Default Credentials (ADC) account has the `serviceusage.services.use` permission on the quota project
      from GCloud's context.
      - Use the `gcloud auth application-default login --disable-quota-project` command if you:
      - Do not have a project with the `serviceusage.services.use` permission.
      - Want to always bill the project owning the resources.

### Set up Anthropic in the AI Gateway

You must set up Anthropic because some GitLab Duo features use Anthropic models.

1. Complete an [access request](https://gitlab.com/gitlab-com/team-member-epics/access-requests/-/issues/new?issuable_template=AI_Access_Request).
1. Sign up for an Anthropic account and [create an API key](https://docs.anthropic.com/en/docs/getting-access-to-claude).
1. Update the [application settings file](https://gitlab.com/gitlab-org/modelops/applied-ml/code-suggestions/ai-assist/-/blob/main/docs/application_settings.md) in AI Gateway:

   ```shell
   # <GDK-root>/gitlab-ai-gateway/.env

   ANTHROPIC_API_KEY='<your-anthropic-api-key>'
   ```

### Optional: Enable logging in AI Gateway

Logging makes it easier to debug any issues with GitLab Duo requests.

To enable logging, update the [application settings file](https://gitlab.com/gitlab-org/modelops/applied-ml/code-suggestions/ai-assist/-/blob/main/docs/application_settings.md) in AI Gateway:

```shell
# <GDK-root>/gitlab-ai-gateway/.env

AIGW_LOGGING__LEVEL=debug
AIGW_LOGGING__FORMAT_JSON=false
AIGW_LOGGING__TO_FILE='./ai-gateway.log'
```

For example, you can watch the log file with the following command when in the
`gitlab-ai-gateway` directory:

```shell
# <GDK-root>/gitlab-ai-gateway

tail -f ai-gateway.log | fblog -a prefix -a suffix -a current_file_name -a suggestion -a language -a input -a parameters -a score -a exception
```

## Troubleshooting

### Error: `Activated Python version 3.XX.X is not supported`

The Rake task calls a makefile, [`Make.gitlab-ai-gateway.mk`](https://gitlab.com/gitlab-org/gitlab-development-kit/-/blob/main/support/makefiles/Makefile.gitlab-ai-gateway.mk?ref_type=heads),
that installs dependencies defined in the AI Gateway [tool version file](https://gitlab.com/gitlab-org/modelops/applied-ml/code-suggestions/ai-assist/-/blob/main/.tool-versions?ref_type=heads). The makefile will install Python version 3.10, but the system may return an error message if a different version of Python has been installed from a separate source:

```plaintext
The currently activated Python version 3.XX.X is not supported by the project (~3.10.0).
```

To resolve this issue, you should install the following dependency versions with `asdf`:

```shell
asdf install python 3.10.14
```
