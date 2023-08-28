---
stage: manage
group: foundations
info: To determine the technical writer assigned to the Stage/Group associated with this page, see https://about.gitlab.com/handbook/product/ux/technical-writing/#assignments
---

# Lesson 2 Migrating button components

In this lesson you work on the Pajamas Migration project.

*Please note that this lesson is not yet complete.*

The focus of this lesson is to help you get set up so that you can help migrate buttons styled with the outdated class `gl-button` to Pajamas compliant ViewComponents.
To do so, we have to learn:

- The GitLab Pajamas Design System.
- Issue maintenance at GitLab.
- HAML basics.
- How to ask for help at GitLab.

After we have learned these 4 things, a GitLab team member will do a live coding demo.
In the demo, they'll use each of the things learned by completing a button migration, so that you can complete a migration by yourself.

## Introduction to The Pajamas Design System

<div class="video-fallback">
  See the video: <a href="https://www.youtube.com/watch?v=6nZvB6rIY64">Introduction to The Pajamas Design System</a>.
</div>
<figure class="video-container">
  <iframe src="https://www.youtube-nocookie.com/embed/6nZvB6rIY64" frameborder="0" allowfullscreen> </iframe>
</figure>

The Pajamas Design System is an integral part of GitLab frontend development, ensuring consistent styling and a unified user interface across the platform.
This guide will help you understand the use of the Pajamas Design System, particularly when it comes to ViewComponents used in HAML files.

### What is the Pajamas Design System?

The [Pajamas Design System](https://design.gitlab.com) is the style guide for [the GitLab project](https://gitlab.com/gitlab-org/gitlab). It includes the [GitLab UI](https://gitlab-org.gitlab.io/gitlab-ui) component library, which contains both Vue Components for use with Vue.js and ViewComponents for use with HAML. By utilizing the component libraries, we can ensure consistency in styling across GitLab (the product). When changes are needed, they can be made in one place, resulting in a uniform user experience.

#### ViewComponents in HAML

HAML is a front-end framework used by GitLab.
In this context, ViewComponents refer to HAML methods that generate a Pajamas compliant button component.
You can fine more information in the [HAML View Components documentation](/ee/development/fe_guide/view_component.md).

#### How to Use Pajamas Button ViewComponents

To use Pajamas button components, refer to the [GitLab UI component library's documentation](/ee/development/fe_guide/view_component.md#button).
The documentation provides a detailed explanation of how to use various components, including buttons.
By following the provided examples, you can easily incorporate Pajamas button components into your codebase.

#### Additional Resources

To learn more about the Pajamas Design System and its components, refer to the comprehensive [Pajamas Design System documentation](https://design.gitlab.com).
It provides in-depth information on various components, including buttons, and offers valuable insights for front-end development in GitLab.
There is a more in-depth introduction to ViewComponents in this [video on YouTube](https://www.youtube.com/watch?v=akRhUbvtnmo).
