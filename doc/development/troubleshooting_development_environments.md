---
stage: none
group: Development
info: "See the Technical Writers assigned to Development Guidelines: https://about.gitlab.com/handbook/product/ux/technical-writing/#assignments-to-development-guidelines"
---

# Troubleshooting development environments

## RSpec reporting missing gems

Sometimes, running spec tests with RSpec produces some errors about missing Ruby gems,
even if `bundle install` reports that all the required gems are installed.

One possible solution is to check whether there are any `BUNDLE...`
environment variables set, specifically `BUNDLE_GEMFILE`.

You can check the environment variables by running the following command
on the console you're using to run the spec tests:

```shell
printenv | grep BUNDLE
```

If you see the `BUNDLE_GEMFILE` environment variable is set, you need to check it's correct.
For example, if you are trying to run spec tests for a project different than GitLab but `BUNDLE_GEMFILE`
points to a `Gemfile` file path inside the GDK or GitLab project folder, `bundle` doesn't work.

Possible solutions are:

- If using Visual Studio Code, restart the Visual Studio Code instance or its terminal.
- If using a console terminal, restart the terminal or use a different one.
