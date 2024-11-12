gitlab_docs_hugo_dir = ${gitlab_development_root}/gitlab-docs-hugo

make_docs_hugo = $(Q)make -C ${gitlab_docs_hugo_dir}

ifeq ($(gitlab_docs_hugo_enabled),true)
gitlab-docs-hugo-setup: gitlab-docs-hugo/.git gitlab-docs-hugo-deps gitlab-docs-hugo-migrate gitlab-docs-yarn-build
else
gitlab-docs-hugo-setup:
	@true
endif

gitlab-docs-hugo/.git:
	$(Q)support/component-git-clone ${git_params} ${gitlab_docs_hugo_repo} gitlab-docs-hugo

gitlab-docs-hugo/.git/pull: gitlab-docs-hugo/.git
	@echo
	@echo "${DIVIDER}"
	@echo "Updating gitlab-org/gitlab-docs-hugo"
	@echo "${DIVIDER}"
	$(Q)support/component-git-update gitlab_docs_hugo "${gitlab_docs_hugo_dir}" main main

.PHONY: gitlab-docs-hugo-deps
gitlab-docs-hugo-deps: gitlab-docs-hugo-asdf-mise-install gitlab-docs-hugo-yarn

gitlab-docs-hugo-asdf-mise-install:
	@echo
	@echo "${DIVIDER}"
	@echo "Installing tools from ${gitlab_docs_hugo_dir}/.tool-versions"
	@echo "${DIVIDER}"
	$(Q)cd ${gitlab_docs_hugo_dir} && ASDF_DEFAULT_TOOL_VERSIONS_FILENAME="${gitlab_docs_hugo_dir}/.tool-versions" make install-dependencies

gitlab-docs-hugo-yarn:
	$(Q)cd ${gitlab_docs_hugo_dir} && corepack enable && make install-nodejs-dependencies

ifeq ($(gitlab_docs_hugo_run_migration_scripts),true)
gitlab-docs-hugo-migrate:
	@echo
	@echo "${DIVIDER}"
	@echo "Running GitLab Docs Hugo migration scripts"
	@echo "${DIVIDER}"
	$(make_docs_hugo) clone-docs-projects
else ifeq ($(gitlab_docs_hugo_enabled),true)
gitlab-docs-hugo-migrate:
	@echo
	@echo "${DIVIDER}"
	@echo "Fetching files required by GitLab Docs Hugo"
	@echo "${DIVIDER}"
	$(Q)cd ${gitlab_docs_hugo_dir} && go run cmd/gldocs/main.go fetch
else
gitlab-docs-hugo-migrate:
	@true
endif

ifeq ($(gitlab_docs_hugo_enabled),true)
gitlab-docs-yarn-build:
	@echo
	@echo "${DIVIDER}"
	@echo "Running vite"
	@echo "${DIVIDER}"
	$(Q)cd ${gitlab_docs_hugo_dir} && yarn build
else
gitlab-docs-yarn-build:
	@true
endif

.PHONY: gitlab-docs-hugo-update
ifeq ($(gitlab_docs_hugo_enabled),true)
gitlab-docs-hugo-update: gitlab-docs-hugo-update-timed
else
gitlab-docs-hugo-update:
	@true
endif

.PHONY: gitlab-docs-hugo-update-run
gitlab-docs-hugo-update-run: gitlab-docs-hugo/.git/pull gitlab-docs-hugo-deps gitlab-docs-hugo-migrate gitlab-docs-yarn-build
