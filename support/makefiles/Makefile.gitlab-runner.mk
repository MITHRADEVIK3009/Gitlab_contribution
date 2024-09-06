gitlab_runner_dir = ${gitlab_development_root}/gitlab-runner

# For the runner service, not the repository
.PHONY: runner-setup
runner-setup: gitlab-runner-config.toml

.PHONY: gitlab-runner-setup
ifeq ($(gitlab_runner_enabled),true)
gitlab-runner-setup: gitlab-runner/.git/pull
else
gitlab-runner-setup:
	@true
endif

.PHONY: gitlab-runner-update
ifeq ($(gitlab_runner_enabled),true)
gitlab-runner-update: gitlab-runner/.git/pull
else
gitlab-runner-update:
	@true
endif

gitlab-runner-asdf-install:
ifeq ($(asdf_opt_out),false)
	@echo
	@echo "${DIVIDER}"
	@echo "Installing asdf tools from ${gitlab_runner_dir}/.tool-versions"
	@echo "${DIVIDER}"
	$(Q)cd ${gitlab_runner_dir} && ASDF_DEFAULT_TOOL_VERSIONS_FILENAME="${gitlab_runner_dir}/.tool-versions" asdf install
	$(Q)cd ${gitlab_runner_dir} && asdf reshim
else ifeq ($(mise_enabled),true)
	@echo
	@echo "${DIVIDER}"
	@echo "Installing mise tools from ${gitlab_runner_dir}/.tool-versions"
	@echo "${DIVIDER}"
	$(Q)cd ${gitlab_runner_dir} && mise install -y
else
	@true
endif

gitlab-runner/.git:
	$(Q)support/component-git-clone ${git_params} ${gitlab_runner_repo} gitlab-runner

gitlab-runner/.git/pull: gitlab-runner/.git
	@echo
	@echo "${DIVIDER}"
	@echo "Updating gitlab-org/gitlab-runner"
	@echo "${DIVIDER}"
	$(Q)support/component-git-update gitlab_runner "${gitlab_runner_clone_dir}" main main
