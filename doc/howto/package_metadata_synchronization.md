# Enable Package Metadata Database synchronization

The SBOM-based security scanning and license compliance features rely on a data synchronization process that is disabled
by default on the GDK. To develop these features, you must:

1. Enable the Package Metadata Database (PMDB) synchronization features.
1. Populate the local PMDB.

## Enable PMDB synchronization features on your GDK

1. Add `export PM_SYNC_IN_DEV=true` to your GDK [`env.runit` file](../runit.md#modify-service-configuration).

## Populate local PMDB

Package metadata is synchronized from PMDB to your local GitLab database. While this data is
normally updated through CRON jobs, you can populate your local database immediately using the following commands.
Run each of these commands from the root directory of your GDK instance.

### Synchronize license compliance data

To synchronize the license compliance data:

1. Import the SPDX license catalog:

   ```shell
   ./bin/rails runner 'ImportSoftwareLicensesWorker.new.perform'
   ```

1. Configure the synchronization options
   in [the Admin panel](https://docs.gitlab.com/ee/administration/settings/security_and_compliance.html#choose-package-registry-metadata-to-sync).

1. Synchronize package license data from PMDB:

   ```shell
   ./bin/rails runner 'PackageMetadata::LicensesSyncWorker.perform_async'
   ```

### Synchronize security advisory data

To synchronize security advisory data:

```shell
./bin/rails runner 'PackageMetadata::AdvisoriesSyncWorker.perform_async'
```

### Synchronize CVE enrichment data

To synchronize vulnerability information enrichment:

```shell
./bin/rails runner 'PackageMetadata::CveEnrichmentSyncWorker.perform_async'
```
