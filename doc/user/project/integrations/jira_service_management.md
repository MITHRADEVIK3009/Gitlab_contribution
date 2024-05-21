---
stage: Manage
group: Import and Integrate
info: To determine the technical writer assigned to the Stage/Group associated with this page, see https://handbook.gitlab.com/handbook/product/ux/technical-writing/#assignments
---

# Jira Service Management

DETAILS:
**Tier:** Free, Premium, Ultimate
**Offering:** GitLab.com, Self-managed, GitLab Dedicated

The Jira Service Management integration sets up deployment tracking 
for your service project to seamlessly create change requests 
when your team initiates deployments to selected services.

See also the [Jira Service Management documentation](https://support.atlassian.com/jira-service-management-cloud/docs/set-up-deployment-tracking/).

## Setup

In order to activate this integration [GitLab For Jira](https://marketplace.atlassian.com/apps/1221011/gitlab-for-jira-cloud)
should also be activated for the group.
 
Complete these steps in Jira Service Management, 
1. From your service project, go to Project settings, and then Change management.
1. Select Connect pipeline.
1. Select your CI/CD tool to connect (Jenkins, CircleCI, Octopus Deploy), then select Next.
1. Select Create a new service, then select Next.
1. Enter the Name, select the Tier, and enter a Description, then select Next.
1. Select the Environment type and Request type.
1. Select Connect.
1. Copy the service's ID.

Complete these steps in GitLab:

1. On the left sidebar, select **Search or go to** and find your project.
1. Select **Settings > Integrations**.
1. Select **Jira Service Management**.
1. Ensure that the **Active** toggle is enabled.
1. Paste the service's ID you generated in step 8.
1. Select **Save changes**.