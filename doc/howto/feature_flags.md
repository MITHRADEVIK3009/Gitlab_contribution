# Using feature flags

With the [Rails console started](rails_console.md) in the GDK:

To enable a feature flag for the instance

```shell
Feature.enable(:<dev_flag_name>)
```

To disable a feature flag for the instance

```shell
Feature.disable(:<dev_flag_name>)
```

Feature flags can be enabled and disabled for specific projects

```shell
# To enable for a specific project:
Feature.enable(:<dev_flag_name>, Project.find(<project id>))

# To disable for a specific project:
Feature.disable(:<dev_flag_name>, Project.find(<project id>))
```
