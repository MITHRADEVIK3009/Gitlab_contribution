# AutoFlow (experimental)

The following sections document how to set up AutoFlow in GDK.

AutoFlow is experimental and may break at any time.

## Enable AutoFlow in KAS

To use AutoFlow with the GDK, you must configure the agent server for Kubernetes (KAS) to use it.

AutoFlow requires access to a running
[Temporal](https://temporal.io) server.
You may use the `./support/temporal` script to automatically
install and start a Temporal development server.
The script will also tell you how to configure AutoFlow
with this particular Temporal server instance.

## Enable AutoFlow in Rails

To enable AutoFlow in Rails, an administrator can enable the `autoflow_enabled`
feature flag. AutoFlow support is scoped to projects.
