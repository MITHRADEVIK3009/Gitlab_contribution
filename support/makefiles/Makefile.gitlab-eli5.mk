gitlab_eli5_dir = ${gitlab_development_root}/gitlab-eli5

.PHONY: gitlab-eli5-setup
ifeq ($(gitlab_eli5_enabled),true)
gitlab-eli5-setup: gitlab-eli5-setup-timed
else
gitlab-eli5-setup:
	@true
endif

.PHONY: gitlab-eli5-setup-run
gitlab-eli5-setup-run: gitlab-eli5/.git gitlab-eli5-common-setup

.PHONY: gitlab-eli5-common-setup
gitlab-eli5-common-setup: ${gitlab_eli5_dir}/evaluation_scripts/chat/.env ${gitlab_eli5_dir}/evaluation_scripts/code_suggestions/.env gitlab-eli5-asdf-install gitlab-eli5-local-setup

${gitlab_eli5_dir}/evaluation_scripts/chat/.env:
	$(Q)cd ${gitlab_eli5_dir} && cp evaluation_scripts/chat/.env.example evaluation_scripts/chat/.env

${gitlab_eli5_dir}/evaluation_scripts/code_suggestions/.env:
	$(Q)cd ${gitlab_eli5_dir} && cp evaluation_scripts/code_suggestions/.env.example evaluation_scripts/code_suggestions/.env

.PHONY: gitlab-eli5-asdf-install
gitlab-eli5-asdf-install:
ifeq ($(asdf_opt_out),false)
	@echo
	@echo "${DIVIDER}"
	@echo "Installing asdf tools from ${gitlab_eli5_dir}/.tool-versions"
	@echo "${DIVIDER}"
	$(Q)cd ${gitlab_eli5_dir} && egrep -v '^#' .tool-versions | awk '{ print $$1 }' | xargs -L 1 asdf plugin add
	$(Q)cd ${gitlab_eli5_dir} && ASDF_DEFAULT_TOOL_VERSIONS_FILENAME="${gitlab_eli5_dir}/.tool-versions" asdf install
	$(Q)cd ${gitlab_eli5_dir} && asdf reshim
else ifeq ($(mise_enabled),true)
	@echo
	@echo "${DIVIDER}"
	@echo "Installing mise tools from ${gitlab_eli5_dir}/.tool-versions"
	@echo "${DIVIDER}"
	$(Q)cd ${gitlab_eli5_dir} && mise insstall -y
else
	@true
endif

.PHONY: gitlab-eli5-local-setup
gitlab-eli5-local-setup:
	@echo
	@echo "${DIVIDER}"
	@echo "Running ./setup.sh in ${gitlab_eli5_dir}"
	@echo "${DIVIDER}"
	$(Q)cd ${gitlab_eli5_dir} && ./setup.sh

.PHONY: gitlab-eli5-update
ifeq ($(gitlab_eli5_enabled),true)
gitlab-eli5-update: gitlab-eli5-update-timed
else
gitlab-eli5-update:
	@true
endif

.PHONY: gitlab-eli5-update-run
gitlab-eli5-update-run: gitlab-eli5/.git/pull gitlab-eli5-common-setup

gitlab-eli5/.git:
	$(Q)support/component-git-clone ${git_params} ${gitlab_eli5_repo} gitlab-eli5

.PHONY: gitlab-eli5/.git/pull
gitlab-eli5/.git/pull: gitlab-eli5/.git
	@echo
	@echo "${DIVIDER}"
	@echo "Updating gitlab-org/gitlab-eli5"
	@echo "${DIVIDER}"
	$(Q)support/component-git-update gitlab_eli5 gitlab-eli5 main main
