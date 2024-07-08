# GitLab AI Gateway

Configure the [GitLab AI Gateway](https://gitlab.com/gitlab-org/modelops/applied-ml/code-suggestions/ai-assist)
to run locally in GDK.

This installation method is a simpler alternative to
[manually cloning, installing, and running the AI Gateway locally](https://gitlab.com/gitlab-org/modelops/applied-ml/code-suggestions/ai-assist#how-to-run-the-server-locally).

## Install

1. Run `gdk config set gitlab_ai_gateway.enabled true`.
1. Run `gdk update`, which clones the AI Gateway repository to `<GDK-root>/gitlab-ai-gateway` and installs the dependencies.
1. If you are running a self-managed instance and intend to use self-hosted models, make sure that you have the following environment variables configured:

   ```shell
   CLOUD_CONNECTOR_SELF_SIGN_TOKENS=1 # Avoid setting up CDot for receiving a token for Cloud Connector features (e.g., air-gapped customers)
   AI_GATEWAY_URL=URL
   ```

After the installation, continue [the rest of the setup](https://docs.gitlab.com/ee/development/ai_features/index.html#local-setup).

## Start server

After completing the setup, you can start the server:

1. Run `gdk start` to run all services, including AI Gateway.
1. You can watch the status of the service by running `gdk tail gitlab-ai-gateway`
1. Go to the [OpenAPI playground in AI Gateway](http://localhost:5052/docs)
   to verify that the GitLab AI Gateway started.

Alternatively, you can run `poetry run ai_gateway` at `<GDK-root>/gitlab-ai-gateway` to run only AI Gateway.
This is the primary way to develop and debug features in AI Gateway.

For more information, see the
[AI features based on 3rd-party integrations](https://docs.gitlab.com/ee/development/ai_features/index.html)
page.
