---
stage: none
group: Development
info: "See the Technical Writers assigned to Development Guidelines: https://about.gitlab.com/handbook/product/ux/technical-writing/#assignments-to-development-guidelines"
---

# Troubleshooting development environments

## RSpec complaining about missing gems

It has been noted that, in some occasions, running spec tests with RSpec raised some
errors about missing Ruby gems, even if `bundle install` reports all the required
gems as installed.

In such cases, one possible solution is to check whether there are any `BUNDLE...`
environment variables set, specifically `BUNDLE_GEMFILE`.

We can check that by running the following command on the console we're using to
run the spec tests:

```shell
printenv | grep BUNDLE
```

If we see the `BUNDLE_GEMFILE` environment variable set, we have to make sure it's right.
For example, if we are trying to run spec tests for the triage-ops project but `BUNDLE_GEMFILE`
points to a `Gemfile` file path inside the GDK or GitLab project folder, bundle doesn't work.

Possible solutions to that are:

- If using Visual Studio Code, restart the Visual Studio Code instance or its terminal
- If using a console terminal, restart the terminal or use a different one
