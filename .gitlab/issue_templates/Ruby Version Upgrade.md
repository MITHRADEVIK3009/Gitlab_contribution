<!-- Replace `<RUBY_VERSION>` with the new Ruby version. -->

## Overview

The goal of this issue is to upgrade the Ruby version to `<RUBY_VERSION>`.

### Prior to Starting to Upgrade Ruby Version

- [ ] Confirm the new Ruby version is available in [asdf-ruby](https://github.com/asdf-vm/asdf-ruby).
- [ ] Read the [Ruby upgrade guidelines](https://docs.gitlab.com/development/ruby_upgrade/).

### Checklist

- [ ] Ensure the version of Ruby is added in the following projects:
  - [ ] [gitlab-build-images](https://gitlab.com/gitlab-org/gitlab-build-images)
    - [ ] [custom-docker-build](https://gitlab.com/gitlab-org/gitlab-build-images/-/blob/master/scripts/lib/custom-docker-build)
    - [ ] [gitlab.images.yml](https://gitlab.com/gitlab-org/gitlab-build-images/-/blob/master/.gitlab/ci/gitlab.images.yml)
  - [ ] [omnibus-gitlab](https://gitlab.com/gitlab-org/omnibus-gitlab/-/blob/master/config/software/ruby.rb)
  - [ ] [CNG](https://gitlab.com/gitlab-org/build/CNG/-/blob/master/ci_files/variables.yml)
- [ ] Update the version of Ruby in the `.tool-versions` file for the following projects:
  - [ ] [gitaly](https://gitlab.com/gitlab-org/gitaly)
  - [ ] [gitlab](https://gitlab.com/gitlab-org/gitlab)
  - [ ] [gitlab-shell](https://gitlab.com/gitlab-org/gitlab-shell)
  - [ ] [gitlab-development-kit](https://gitlab.com/gitlab-org/gitlab-development-kit)
    - [ ] Update [`MISC_RUBY_PATCHES`](https://gitlab.com/gitlab-org/gitlab-development-kit/-/blob/910b6f294341910a7427bd381052f520aa3fc8b5/support/bootstrap#L57-63) so that the Ruby version gets installed with patches.
    - [ ] Create an announcement in the [`data/announcements`](https://gitlab.com/gitlab-org/gitlab-development-kit/-/tree/main/data/announcements) directory.
  - [ ] [omnibus-gitlab](https://gitlab.com/gitlab-org/omnibus-gitlab)
- [ ] Test the GDK using the new Ruby version by running `verify-*` jobs in CI pipelines ensure the compatibility.
- [ ] Test the the Remote Development GDK docker image by creating a workspace from the GDK repository.
- [ ] Test the Gitpod GDK docker image using the new Ruby version by running `verify-gitpod-workspace-image` job in CI pipelines.

### Announcement

Once the upgrade is ready to take place, an announcement should be made in the `#gdk` Slack channel with a message using the following message as an example:

```
Hey team! Please be advised that an upgrade of the Ruby version to ________ is scheduled to take place on ________. If you experience any issues or have any concerns, please contact to us in this issue: ________. Thank you for your understanding.
```

/label ~"Category:GDK" ~"gdk-reliability" ~"group::developer tooling" ~"type::maintenance" ~"maintenance::dependency"

<!-- template sourced from https://gitlab.com/gitlab-org/gitlab-development-kit/-/blob/main/.gitlab/issue_templates/Ruby Version Upgrade.md -->
