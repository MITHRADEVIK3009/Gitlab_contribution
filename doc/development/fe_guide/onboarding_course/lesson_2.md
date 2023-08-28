---
stage: manage
group: foundations
info: To determine the technical writer assigned to the Stage/Group associated with this page, see https://about.gitlab.com/handbook/product/ux/technical-writing/#assignments
---

# Lesson 2

<div class="video-fallback">
  See the video: <a href="https://www.youtube.com/watch?v=2qpkvIy9qiw">Lesson 2 intro</a>.
</div>
<figure class="video-container">
  <iframe src="https://www.youtube-nocookie.com/embed/2qpkvIy9qiw" frameborder="0" allowfullscreen> </iframe>
</figure>

In this lesson you work on the Pajamas Migration project.
The focus of this lesson is to help you get set up so that you can help migrate buttons styled with the outdated class `gl-button` to Pajamas compliant ViewComponents.
To do so, we have to learn:

- What is the Pajamas Design System?
- HAML basics.
- Issue maintenance at GitLab.
- How to ask for help at GitLab.

After we have learned these 4 things, a GitLab team member will do a live coding demo.
In the demo, they'll use each of the things learned by completing a button migration, so that you can complete a migration by yourself.

## Pajamas Design System: Migrating button components

<div class="video-fallback">
  See the video: <a href="https://www.youtube.com/watch?v=6nZvB6rIY64">What is The Pajamas Design System</a>.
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

## Best Practices for Issue Maintenance at GitLab

<div class="video-fallback">
  See the video: <a href="https://www.youtube.com/watch?v=_AqGA90D8FI">Issue/Ticket Maintenance at GitLab</a>.
</div>
<figure class="video-container">
  <iframe src="https://www.youtube-nocookie.com/embed/_AqGA90D8FI" frameborder="0" allowfullscreen> </iframe>
</figure>

### Introduction

In software development projects, effective issue maintenance plays a vital role in ensuring the smooth progression of tasks.
Properly managing and addressing issues can greatly enhance project efficiency and collaboration among team members.
This lesson aims to provide a comprehensive guide on the best practices for issue maintenance, enabling software developers to make informed decisions and contribute effectively to the project.

### Selecting relevant issues

When choosing issues to work on, it is crucial to consider their relevance and impact.
Focus on unassigned issues to avoid duplicating efforts and ensure efficient utilization of resources.
Prioritize issues related to specific components or files that align with your expertise or the project's current focus.

### Understanding previous attempts

Before diving into an issue, take the time to review any previous attempts made by other contributors.
This step provides valuable insights into the problem's history, potential challenges, and existing solutions.
Evaluate the information available, especially for older issues, as it may be outdated or require additional research.

### Providing feedback

If you decide not to work on a particular issue, it is essential to provide feedback to help project organizers and other contributors understand your reasoning.
Comment on the issue, stating the specific challenges you encountered or any limitations that prevented you from proceeding.
This feedback assists future contributors in making informed decisions and encourages a collaborative environment.

### Handover and collaboration

In cases where you encounter difficulties or are unable to continue working on an issue, consider creating a draft merge request.
This allows others to build upon your progress and contribute to the resolution.
Clearly document your progress, challenges faced, and any relevant information in the draft merge request and comment on the issue to facilitate a seamless handover.
This practice promotes collaboration and enables the smooth continuation of work by subsequent contributors.

### Notifying deprecated or unnecessary issues

If you come across an issue that appears unnecessary or is likely to be deprecated due to project changes, it is highly valuable to bring this to the attention of the relevant team.
Comment on the issue and tag the appropriate team to ensure proper resolution or removal.
This proactive approach assists in maintaining a clean and up-to-date issue backlog. If you can't find who to ping, you can always tag our MR coaches team with the handle `@gitlab-org/coaches`.

### Documentation and knowledge sharing

When seeking assistance or providing updates on an issue, ensure your comments contain clear explanations of the problem, attempted solutions, and any errors encountered.
This documentation serves as a valuable resource for future reference, both for yourself and others.
It helps create a searchable knowledge base, enabling easy problem-solving and reducing duplicated efforts.

## Introduction to HAML: A simplified HTML templating language for Ruby on Rails

<div class="video-fallback">
  See the video: <a href="https://www.youtube.com/watch?v=R-jNXOpqf04">Introduction to HAML at GitLab</a>.
</div>
<figure class="video-container">
  <iframe src="https://www.youtube-nocookie.com/embed/R-jNXOpqf04" frameborder="0" allowfullscreen> </iframe>
</figure>

In the world of web development, HTML plays a crucial role in defining the structure and layout of web pages.
However, writing HTML code can often be cumbersome and repetitive, leading to increased development time and potential errors.
To simplify the process, developers have turned to templating languages like HAML (HTML Abstraction Markup Language).
In this lesson, we'll explore the basics of HAML and its usage within Ruby on Rails projects.

### What is HAML?

HAML is an HTML templating language designed specifically for Ruby on Rails, a popular web application framework.
It aims to streamline HTML syntax by using a more concise and intuitive approach.
HAML achieves this by replacing the traditional opening and closing tags of HTML with percentage signs (%) followed by the HTML element name.

### Simplified syntax with HAML

One of the main advantages of HAML is its simplified syntax.
Let's take a look at a few key features:

#### Indentation and Spacing

In HAML, indentation and spacing are crucial as they determine the parent-child relationships between elements.
Elements that are indented beneath another element are considered its children.
This indentation-based structure helps maintain readability and organization within the code.

#### Class and ID specification

To specify classes and IDs in HAML, we use the dot (.) for classes and the hash (#) for IDs.
For example, if we want to create a `div` element with a class of "my-class," we would write it as `.my-class` in HAML.

#### HAML files in Rails Projects

HAML files are typically located in the "views" folder of a Ruby on Rails project.
These files handle server-side rendering and contain the HAML code responsible for generating the HTML output.

#### Functions, symbols, and key-value pairs

HAML supports the usage of functions, symbols, and key-value pairs within its syntax.
Functions, similar to method calls in Ruby, enable the execution of specific actions.
Symbols, denoted by a colon (:) before the variable name, represent the variable itself.
Key-value pairs, often referred to as hashes in Ruby, allow the assignment of values to specific keys.

#### Optional curly brackets

While the use of curly brackets ({}) is optional in HAML, they are employed to define key-value pairs or specify multiple items in certain cases.
For instance, when passing options to a function, curly brackets can enclose the key-value pairs, but they are not mandatory if the options are the last parameter.

### HAML code examples

To better understand HAML in practice, let's explore some code snippets and their corresponding functionality:

```haml
%h1.page-title{class: "GL-font-size-h-display"}
  = _("Welcome to My Blog")

%p
  = _("Check out my latest article: ")
  = link_to(_("Read now"), article_path(@latest_article))

= form_for @user do |f|
  .form-group
    = f.label :name
    = f.text_field :name

  .form-group
    = f.label :email
    = f.email_field :email

  .form-group
    = f.submit "Save Changes", class: "btn btn-primary"
```

In this example, we have an H1 heading with a class of "page-title." The heading content is derived from a translation function.
We also have a paragraph element containing dynamic text and a link to the latest article.
Additionally, we showcase the usage of a form with form fields and a submit button.

#### Linting and formatting tools for HAML

To ensure code quality and consistency, it is essential to utilize linting and formatting tools.
In the case of HAML, RuboCop is a popular linter that helps identify potential issues and enforce coding conventions.
RuboCop can be used to manually lint HAML files from the command line, and it can also automatically fix certain formatting problems.

While there are other HAML-specific linting and formatting tools available, using RuboCop is a common practice in the Ruby on Rails community.

## Effective ways to seek help and ask questions in GitLab

<div class="video-fallback">
  See the video: <a href="https://www.youtube.com/watch?v=tiuenI8W99g">How to ask for help</a>.
</div>
<figure class="video-container">
  <iframe src="https://www.youtube-nocookie.com/embed/tiuenI8W99g" frameborder="0" allowfullscreen> </iframe>
</figure>

Whether you encounter issues in your development process or need clarification on certain topics, knowing how to ask for help can significantly enhance your productivity and collaboration within the GitLab ecosystem.

### Tagging a GitLab team member in an issue or merge request

When facing a challenge or seeking assistance related to a specific issue or merge request (MR), GitLab provides various options to get help.
One approach is to ask the GitLab bot: `@gitlab-bot help` in a comment, explicitly requesting assistance.
The GitLab bot acts as a liaison, connecting you with the merge request coaches who can provide guidance and support directly on the issue or MR.

Another method involves identifying the reviewers or maintainers of a GitLab project.
You can locate this information in the [handbook](https://about.gitlab.com/handbook/product/categories/) and mention them in your comment, allowing them to contribute their expertise to the discussion.
By tagging relevant individuals or teams, you can ensure that your request reaches the right audience for timely assistance.

### Finding the right team to ask

Determining which team to reach out to can sometimes be challenging.
To address this, GitLab handbook offers comprehensive information on different teams within the organization.
By referring to the handbook, you can locate the specific team responsible for the area you need help with.
For example, if you have a question about product-related matters or design, you can directly approach the product manager or the engineering manager associated with that team.
Having a clear understanding of which team to ask can streamline the process and lead to more effective resolutions.

### Leveraging GitLab Discord

The [GitLab Community Discord](https://discord.gg/gitlab) is an invaluable resource for immediate assistance and engaging with the GitLab community.
Joining the Discord server allows you to interact with a diverse group of contributors from around the world.
By asking questions in this collaborative environment, you can receive prompt responses and engage in discussions with fellow community members.
The GitLab Discord community is known for its friendliness and willingness to help, making it an excellent platform for seeking guidance.

### Asking questions in an asynchronous environment

Asynchronous communication is a fundamental aspect of remote work at GitLab.
Since team members work across different time zones, it's crucial to adapt to this communication style.
When asking a question, it's essential to keep in mind that responses may take several hours or even days.
By embracing this asynchronous approach, you enable flexibility and accommodate different schedules.
GitLab provides guidelines on how to embrace asynchronous communication, ensuring effective collaboration across teams.

### Providing context and demonstrating efforts

When seeking assistance, it's vital to share sufficient context to help others understand your problem quickly.
Clearly articulate your problem statement and provide relevant details, such as the specific code snippet or component causing the issue.
Linking to relevant documentation or resources that support your analysis can further assist the person helping you.
Additionally, highlighting the steps you've taken to solve the problem by yourself demonstrates your effort and allows others to provide more targeted assistance.

### Creating draft merge requests or pushing branches

In situations where you encounter a roadblock and need external input, GitLab recommends pushing a branch or creating a draft MR.
By sharing your work in progress, others can review your changes and provide valuable feedback.
This approach accelerates the troubleshooting process by enabling team members to explore the codebase directly and provide insights based on their expertise.

### Embracing the Contributor Success team

The Contributor Success team plays a crucial role in supporting community members working on GitLab issues and MRs.
They are dedicated to helping contributors succeed and can provide guidance and assistance across various topics.
If you're unsure about a specific aspect or need help setting up a certain feature, reaching out to the Contributor Success Team is highly recommended.
They possess in-depth knowledge of GitLab and can help you navigate any challenges you may encounter.

For more information on embracing asynchronous communication and remote work practices, refer to GitLab handbook.
It offers comprehensive insights into effective collaboration strategies and provides additional resources to enhance your GitLab experience.
