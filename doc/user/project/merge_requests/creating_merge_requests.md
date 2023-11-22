---
stage: Create
group: Code Review
info: To determine the technical writer assigned to the Stage/Group associated with this page, see https://about.gitlab.com/handbook/product/ux/technical-writing/#assignments
description: "How to create merge requests in GitLab."
---

# Creating merge requests **(FREE ALL)**

You can create a merge request on the GitLab UI, by email, or with Git commands.

To create a merge request, you must follow the branch name guide. For more information on branch name rules, see [Name your branch](../repository/branches/index.md#name-your-branch). 

## From the merge request list

You can create a merge request from the list of merge requests.

1. On the left sidebar, select **Search or go to** and find your project.
1. On the left sidebar, select **Merge requests**.
1. In the upper-right corner, select **New merge request**.
1. Select the source branch that contains your changes.
1. Select the target branch you want to merge your changes into.
1. Select **Compare branches and continue**.
1. On the **New merge request** page, complete the fields.
1. Select **Create merge request**.

Merge requests follow a one-to-one branch relationship. Each target branch can have
only one open merge request at a time.

## From an issue

> [Changed](https://gitlab.com/gitlab-org/gitlab/-/issues/349566) the Create merge request button to open the merge request creation form in GitLab 14.8.

You can create a merge request and a branch, or only a branch, from an issue. When you create a merge request from an issue, the new branch and merge request are marked as related to the issue. The issue automatically closes when the merge request is complete unless automatic issue closing is off. For more information, see [Disable automatic issue closing](../issues/managing_issues.md#disable-automatic-issue-closing).

To create a merge request and branch from an issue:

1. On the left sidebar, select **Search or go to** and find your project.
1. On the left sidebar, select **Issues** and find your issue.
1. At the bottom of the issue description, select the **Create merge request**
   dropdown list.
1. In the dialog, make sure **Create merge request and branch** is selected.
1. If you don't want to use the default branch name, enter a different **Branch name**.
1. If you want to base your merge request on a tag, or a branch other than
   the project's default branch, enter a **Source** branch.
1. Select **Create merge request** to open the merge request form.
1. Complete the fields in the **New merge request** form, then select **Create merge request**.

After the branch is created, you can edit files in the repository to fix
the issue. When a merge request is created from the new branch,
the description field displays the [issue closing pattern](../issues/managing_issues.md#closing-issues-automatically)
`Closes #ID`, where `ID` is the ID of the issue. This closes the issue when the
merge request is merged. 

When you create a branch from an issue, the issue ID is automatically included in the branch name. To change the default pattern, see [Configure default pattern for branch names from issues](../issues/managing_issues.md#closing-issues-automatically).

You can also begin your Git branch name with the issue number and a hyphen to link a merge request to an issue. For more information, see [Prefix branch names with issue numbers](../repository/branches/index.md#prefix-branch-names-with-issue-numbers).

## When you add, edit, or upload a file

You can create a merge request when you add, edit, or upload a file to a repository.

1. [Add, edit, or upload](../repository/web_editor.md) a file to the repository.
1. In the **Commit message**, enter a reason for the commit.
1. Select the **Target branch** or create a new branch by typing the name (without spaces).
1. Select the **Start a new merge request with these changes** checkbox or toggle. This checkbox or toggle is visible only
   if the target is not the same as the source branch, or if the source branch is protected.
1. Select **Commit changes**.

## When you create a branch

You can create a merge request when you create a branch.

1. On the left sidebar, select **Search or go to** and find your project.
1. Select **Code > Branches**.
1. Type a branch name and select **New branch**.
1. Above the file list, on the right side, select **Create merge request**.
   A merge request is created. The default branch is the target.
1. Fill out the fields and select **Create merge request**.

## When you use Git commands locally

You can create a merge request by running Git commands on your local machine.

1. Create a branch:

   ```shell
   git checkout -b my-new-branch
   ```

1. Create, edit, or delete files. The stage and commit them:

   ```shell
   git add .
   git commit -m "My commit message"
   ```

1. [Push your branch to GitLab](../../../gitlab-basics/start-using-git.md#send-changes-to-gitlabcom):

   ```shell
   git push origin my-new-branch
   ```

   GitLab prompts you with a direct link for creating a merge request:

   ```plaintext
   ...
   remote: To create a merge request for my-new-branch, visit:
   remote:   https://gitlab.example.com/my-group/my-project/merge_requests/new?merge_request%5Bsource_branch%5D=my-new-branch
   ```

1. Copy the link and paste it in your browser.

You can add other [flags to commands when pushing through the command line](../push_options.md)
to reduce the need for editing merge requests manually through the UI.

## When you work in a fork

You can create a merge request from your fork to contribute back to the main project.

1. On the left sidebar, select **Search or go to** and find your project.
1. Select your fork of the repository.
1. On the left sidebar, select **Code > Merge requests**, and select **New merge request**.
1. In the **Source branch** dropdown list box, select the branch in your forked repository as the source branch.
1. In the **Target branch** dropdown list box, select the branch from the upstream repository as the target branch.
   You can set a [default target project](#set-the-default-target-project) to
   change the default target branch (which can be useful if you are working in a
   forked project).
1. Select **Compare branches and continue**.
1. Select **Create merge request**.

After your work is merged, if you don't intend to
make any other contributions to the upstream project, you can
[unlink your fork](../repository/forking_workflow.md#unlink-a-fork) from its upstream project.

For more information, [see the forking workflow documentation](../repository/forking_workflow.md).

## By sending an email

You can create a merge request by sending an email message to GitLab.
The merge request target branch is the project's default branch.

Prerequisites:

- A GitLab administrator must configure [incoming email](../../../administration/incoming_email.md).
- A GitLab administrator must configure [Reply by email](../../../administration/reply_by_email.md).

To create a merge request by sending an email:

1. On the left sidebar, select **Search or go to** and find your project.
1. Select **Code > Merge requests**.
1. In the upper-right corner, select **Email a new merge request to this project**.
   An email address is displayed. Copy this address.
   Ensure you keep this address private.
1. Open an email and compose a message with the following information:

   - The **To** line is the email address you copied.
   - The subject line is the source branch name.
   - The message body is the merge request description.

1. Send the email message.

A merge request is created.

### Add attachments when creating a merge request by email

You can add commits to a merge request by adding
patches as attachments to the email. All attachments with a filename
ending in `.patch` are considered patches and are processed
ordered by name.

The combined size of the patches can be 2 MB.

If the source branch from the subject does not exist, it is
created from the repository's HEAD or the specified target branch.
You can specify the target branch by using the
[`/target_branch` quick action](../quick_actions.md). If the source
branch already exists, the patches are applied on top of it.

## Set the default target project

> [Introduced](https://gitlab.com/gitlab-org/gitlab/-/merge_requests/58093) in GitLab 13.11.

Merge requests have a source and a target project that are the same, unless
forking is involved. Creating a fork of the project can cause either of these
scenarios when you create a new merge request:

- You target an upstream project (the project you forked, and the default
  option).
- You target your own fork.

To have merge requests from a fork by default target your own fork
(instead of the upstream project), you can change the default.

1. On the left sidebar, select **Search or go to** and find your project.
1. Select **Settings > Merge requests**.
1. In the **Target project** section, select the option you want to use for
   your default target project.
1. Select **Save changes**.

## Troubleshooting

You might not find the **Create merge request** option on your issue page. 

Create merge request will not display if:

- A branch with the same name already exists.
- A merge request already exists for this branch.
- Your project has an active fork relationship.
- Your project is private and the issue is confidential.

To restore **Create merge request** on your issue page, you can remove your project's fork relationship. Aftter you remove a fork relationship, you cannot send merge requests from your project to the source project. For more information, see [Unlink a fork](../repository/forking_workflow.md#unlink-a-fork).
