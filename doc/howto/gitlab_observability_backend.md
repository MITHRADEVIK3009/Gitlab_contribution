# GitLab Observability Backend

Configure the GitLab Observability Backend (GOB) to run locally in GDK. This is required to ingest and query
observability signals metrics, logs, and traces. Using GOB in GDK will help you get up to speed quickly when developing these features.

Learn more about Observability for [tracing](https://docs.gitlab.com/ee/operations/tracing.html), [metrics](https://docs.gitlab.com/ee/operations/metrics.html) and [logs](https://docs.gitlab.com/ee/operations/logs.html) in our documentation.

## Prerequisites

- ClickHouse enabled in your GDK. [[Docs](https://docs.gitlab.com/ee/development/database/clickhouse/clickhouse_within_gitlab.html)]
- An EE Ultimate license in your GDK.
- GDK running as SaaS. [[Docs](https://docs.gitlab.com/ee/development/ee_features.html#simulate-a-saas-instance)]

## Get started

1. Enable the observability feature flag. `Feature.enable(:observability_features)`
1. Enable GOB in GDK by updating `gdk.yml` by running the following command. It is not enabled by default.

   ```shell
      gdk config set gitlab_observability_backend.enabled true
   ```

1. Set the required environment variables by adding the following lines to `<gdk_root>/env.runit`

   ```shell
   export OVERRIDE_OBSERVABILITY_QUERY_URL=http://localhost:9003
   export OVERRIDE_OBSERVABILITY_INGEST_URL=http://localhost:4318
   ```

1. Run `gdk reconfigure`.
1. Run `gdk start` to start the new service.
