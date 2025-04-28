---
title: Tool Upgrade Guides for GDK
---

This documentation provides standardized procedures for upgrading critical development tools in GDK. Following these guidelines ensures a smooth transition between tool versions while minimizing disruption to developers.

## PostgreSQL

This guide outlines the process for updating the default PostgreSQL version in GDK.

The approach described here:

- Installs the new version for all users without making it the default.
- Allows users to manually test with the new version if desired.
- Prevents automatic upgrades of existing databases.

To update the default PostgreSQL:

1. Run initial tests with a scheduled pipeline:
   1. Set the `TARGET_POSTGRES_VERSION` in [`_versions.gitlab-ci.yaml`](https://gitlab.com/gitlab-org/gitlab-development-kit/-/blob/main/.gitlab/ci/_versions.gitlab-ci.yml).
      
      This enables a nightly scheduled pipeline that:
      - Replaces the current PostgreSQL version with the target version.
      - Runs `GDK_SELF_UPDATE=0 gdk update` to install the target version and execute `support/upgrade-postgresql`.
      - Starts GDK via `gdk start`.
      - Performs a basic verification test by sending a `curl` request to the sign-in endpoint.

   Tests currently run on Linux (in Docker).

1. **Monitor integration builds**
   - Observe build results to identify compatibility issues
   - Document all encountered errors and their root causes
   - Create tracking issues for significant problems requiring resolution
   - [`integration:postgres-upgrade` runs](https://gitlab.com/gitlab-org/gitlab-development-kit/-/jobs?name=postgres-upgrade)

1. **Issue Resolution**
   - Address all identified issues with appropriate fixes
   - Test fixes in the scheduled pipeline to verify their effectiveness
   - Update documentation with any special handling required for the new version

1. **Staged Rollout**
   - Update `.tool-versions` to add the new PostgreSQL version.
   - This must be done for both GitLab & GDK repositories.
   - Add a GDK announcement to inform users about the newly installed PostgreSQL version
   - This approach:
     - Installs the new version for all users without making it the default
     - Allows users to manually test with the new version if desired
     - Prevents automatic upgrades of existing databases
   - Example MRs:
     - [Add 16.8 to GDK](https://gitlab.com/gitlab-org/gitlab-development-kit/-/merge_requests/4667)
     - [Add 16.8 to GitLab](https://gitlab.com/gitlab-org/gitlab/-/merge_requests/185192)

1. Verify installation:
   1. Monitor for [installation issues reported by users](https://dashboards.quality.gitlab.net/d/feiggichlw64gf/gdk-command-failure-rates?var-time_interval=1h&orgId=1&from=now-2d&to=now&timezone=browser&var-commands=rake%20update:tool-versions).
   1. Address platform-specific installation problems, particularly macOS and Linux differences.
   1. Update installation scripts and documentation to resolve common issues.

1. Fully deploy the change:
   1. Once installation stability is confirmed, update `.tool-versions` to set the new version as default.
   1. Move the new version to the [first position in the version list](https://dashboards.quality.gitlab.net/d/feiggichlw64gf/gdk-command-failure-rates?var-time_interval=1h&orgId=1&from=now-7d&to=now&timezone=browser&var-commands=rake%20update:tool-versions&var-commands=rake%20preflight-update-checks&var-commands=rake%20gitlab-db-migrate).
   - Communicate the change to all developers through appropriate channels.
   - Provide guidance on handling any post-upgrade issues that may arise.
   
   For example, see these MRs:
     - [13.9 to 14.9](https://gitlab.com/gitlab-org/gitlab-development-kit/-/merge_requests/3263)
     - [14.9 to 16.8](https://gitlab.com/gitlab-org/gitlab-development-kit/-/merge_requests/4647)

### Best practices

- Allow sufficient time between stages for thorough testing.
- Document all encountered issues and their resolutions for future reference.
- Consider platform-specific concerns, especially for macOS and Linux differences.
- Where possible, maintain backward compatibility during the transition period.
- Provide clear developer communication at each major stage of the process.
