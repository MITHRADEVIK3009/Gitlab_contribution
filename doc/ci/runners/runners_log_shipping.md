---
stage: Verify
group: Runner
info: To determine the technical writer assigned to the Stage/Group associated with this page, see https://handbook.gitlab.com/handbook/product/ux/technical-writing/#assignments
description: Configure log shipping with sidecar containers for GitLab Runner
title: Configure log shipping for GitLab Runner
---

{{< details >}}

- Tier: Free, Premium, Ultimate
- Offering: GitLab.com, GitLab Self-Managed

{{< /details >}}

{{< history >}}

- [Introduced](https://gitlab.com/gitlab-org/gitlab/-/issues/387691)

{{< /history >}}

Configure GitLab Runner to work with log shipping sidecars to format and forward logs to external logging systems. This document explains how to set up log shipping for Docker and Kubernetes executors.

You can use sidecar containers with GitLab Runner to:

- Ship logs to external logging systems (like ELK Stack, Splunk, etc.)
- Process logs before shipping (parsing, filtering, etc.)
- Format logs into structured JSON format
- Remove ANSI color codes from logs
- Handle logs from both Docker and Kubernetes executors

## Important considerations

Before implementing log shipping, consider these important points:

### Security considerations

- Logs exposed through the sidecar are not masked by GitLab Runner
- Sensitive data may be exposed in raw log output
- Consider implementing log filtering/masking in your log shipper configuration

### PowerShell considerations

- PowerShell jobs may not emit logs to stdout
- This affects log collection on Kubernetes executors
- Consider using Windows-native logging solutions for PowerShell jobs

### Performance considerations

- Log shipping adds some overhead to job execution
- Monitor resource usage of log shipping containers
- Consider log rotation and retention policies

## Kubernetes Executor Implementation

For Kubernetes executor, you can inject a logging sidecar using a pod spec patch or an admission controller.

In the following examples, `/var/log/gitlab-runner` is used as an example path. Make sure to use the path that matches your GitLab Runner's `logs_base_dir` configuration setting.

1. Create a ConfigMap for your log shipper configuration (example using Fluent Bit):

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: fluent-bit-config
data:
  fluent-bit.conf: |
    [SERVICE]
        Daemon Off
        Parsers_File parsers.conf

    [INPUT]
        Name tail
        Path /var/log/gitlab-runner/*.log
        Parser docker
        Tag gitlab-runner

    [FILTER]
        Name grep
        Match *
        Exclude ansi_code \x1b\[[0-9;]*m

    [OUTPUT]
        Name es
        Match *
        Host elasticsearch-host
        Port 9200
        Index gitlab-runner
        Type doc
```

1. Configure your pod spec patch in `.gitlab-runner/config.toml`:

```toml
[[runners]]
  [runners.kubernetes]
    pod_template_file = "/path/to/pod-template.yml"
```

1. Create a pod template (`pod-template.yml`):

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: gitlab-runner
spec:
  containers:
  - name: build
    volumeMounts:
    - name: logs
      mountPath: /var/log/gitlab-runner
  - name: log-shipper
    image: fluent/fluent-bit:latest
    volumeMounts:
    - name: logs
      mountPath: /var/log/gitlab-runner
    - name: fluent-bit-config
      mountPath: /fluent-bit/etc/
  volumes:
  - name: logs
    emptyDir: {}
  - name: fluent-bit-config
    configMap:
      name: fluent-bit-config
```

## Docker Executor Implementation

For Docker executor, use Docker Compose to run a logging sidecar alongside your build container.

In the following examples, `/var/log/gitlab-runner` is used as an example path. Make sure to use the path that matches your GitLab Runner's `logs_base_dir` configuration setting.

1. Create a Docker Compose file (`docker-compose.yml`):

```yaml
version: '3'
services:
  build:
    image: ${CI_REGISTRY_IMAGE}
    volumes:
      - logs:/var/log/gitlab-runner

  log-shipper:
    image: fluent/fluent-bit:latest
    volumes:
      - logs:/var/log/gitlab-runner:ro
      - ./fluent-bit.conf:/fluent-bit/etc/fluent-bit.conf:ro
    depends_on:
      - build

volumes:
  logs:
```

1. Configure Fluent Bit (`fluent-bit.conf`):

```ini
[SERVICE]
    Daemon Off
    Parsers_File parsers.conf

[INPUT]
    Name tail
    Path /var/log/gitlab-runner/*.log
    Parser docker
    Tag gitlab-runner

[FILTER]
    Name grep
    Match *
    Exclude ansi_code \x1b\[[0-9;]*m

[OUTPUT]
    Name es
    Match *
    Host elasticsearch-host
    Port 9200
    Index gitlab-runner
    Type doc
```

## Supported Log Shippers

You can use various log shippers as sidecars, including:

- Fluent Bit (recommended for its lightweight nature)
- Fluentd
- Logstash
- Vector
- Filebeat

Choose a log shipper based on your specific needs for:

- Log parsing and transformation capabilities
- Output destinations
- Resource usage
- Integration with existing logging infrastructure

## Log processing features

The sidecar approach allows you to implement various log processing features:

### JSON formatting

```ini
[FILTER]
    Name modify
    Match *
    Rename log message
    Add timestamp ${TIMESTAMP}
    Add job_id ${CI_JOB_ID}
```

### ANSI color code removal

```ini
[FILTER]
    Name grep
    Match *
    Exclude ansi_code \x1b\[[0-9;]*m
```

### Sensitive data masking

```ini
[FILTER]
    Name lua
    Match *
    Script mask_sensitive.lua
    Call mask_sensitive
```

### Log structure parsing

```ini
[FILTER]
    Name parser
    Match *
    Key_Name log
    Parser gitlab_log
```

## Troubleshooting

### Log shipping delays

- Check resource allocation for log shipper container
- Verify network connectivity to logging destination
- Monitor buffer sizes and adjust as needed

### Missing logs

- Ensure correct volume mounts and permissions
- Verify log file paths and patterns
- Check for any log rotation issues

### PowerShell log issues

- Configure PowerShell to write logs to file
- Use Windows-native logging solutions
- Consider alternative logging approaches for Windows workloads

## See also

- [GitLab Runner documentation](https://docs.gitlab.com/runner/)
- [Kubernetes executor configuration](https://docs.gitlab.com/runner/executors/kubernetes.html)
- [Docker executor configuration](https://docs.gitlab.com/runner/executors/docker.html)
