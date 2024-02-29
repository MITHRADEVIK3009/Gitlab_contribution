---
stage: none
group: Contributor Success
info: Any user with at least the Maintainer role can merge updates to this content. For details, see https://docs.gitlab.com/ee/development/development_processes.html#development-guidelines-review.
---

# GitLab Beta program - before getting started

[[_TOC_]]

## 1. Create or choose sandbox group for Beta program usage

Whatever you prefer - public or private. The only requirement is that this group must have only one single member (you).
You will need to provide us [ID of this group](../../user/group/index.md#get-the-group-id) in the next step.

## 2. Submit sign up form

Submit [the sign up form](https://about.gitlab.com/community/beta) to participate in GitLab Beta program.

### Why do we ask which GROUP ID will you use for testing purposes?

Some features in the future iterations will require to enable them in specific group scope.
We handle it on our end. From your side - make sure that you passing the right GROUP ID to avoid any related issue.
We prohibit use Beta/Experimental features on your production environment data in the terms of this program.
As an alternative you can copy part of them into you sandbox group if it's allowed.

## 3. Request personal Ultimate trial license

Follow the steps on [this page](https://about.gitlab.com/free-trial) and request free trial for the group you have from the [first step](#1-create-or-choose-sandbox-group-for-beta-program-usage).

### What if I have already used Ultimate license trial?

In this case you need to create us an issue [here](https://gitlab.com/groups/gitlab-community/-/issues).

- title: Requesting additional trial for Beta program participation.
- description: _Pick up "<template-name>" template for issue description and fulfill details._

And we will provide additional one for you.

## 4. Enable GitLab Next

We recommend you to use the latest possible version of GitLab during exploring features in the scope of this program.
[Here is the switch](https://next.gitlab.com/) to use latest [Canary release](https://handbook.gitlab.com/handbook/engineering/infrastructure/environments/canary-stage).
You can switch it back and forth anytime.

## 5. Enable Beta features for your sandbox group

Make sure that Ultimate license is already in place on your [sandbox group](#1-create-or-choose-sandbox-group-for-beta-program-usage) before proceeding this step:

1. Go to your sandbox group
1. On left side bar **Settings -> Billing**.

The instruction how to enable Experimental and Beta features located [here](../../user/group/manage.md#enable-experiment-and-beta-features).

## What is next?

Now you are well-done and ready to start! Here is [the brochure](features.md) with current features that waiting for your feedback.
