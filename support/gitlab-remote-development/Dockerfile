FROM jdkato/vale AS vale-source

FROM ubuntu:22.04

ARG git_checkout_branch
ENV GIT_CHECKOUT_BRANCH $git_checkout_branch

ARG git_remote_origin_url
ENV GIT_REMOTE_ORIGIN_URL $git_remote_origin_url

ARG workspace_user=gitlab-workspaces
ENV WORKSPACE_USER ${workspace_user}

ENV HOME=/home/${WORKSPACE_USER}

ENV WORKSPACE_DIR_NAME ${HOME}/workspace

ENV ASDF_DIR=$WORKSPACE_DIR_NAME/.asdf
ENV ASDF_DATA_DIR=$WORKSPACE_DIR_NAME/.asdf

# See https://gitlab.com/gitlab-org/gitlab-development-kit/-/issues/2807
ARG mise_http_timeout=60s
ENV MISE_HTTP_TIMEOUT $mise_http_timeout
ARG mise_fetch_remote_versions_timeout=60s
ENV MISE_FETCH_REMOTE_VERSIONS_TIMEOUT $mise_fetch_remote_versions_timeout

# See https://gitlab.com/gitlab-org/gitlab-development-kit/-/issues/2611
ENV VITE_RUBY_SKIP_PROXY=false

# --- Install vale (scripts/lint-doc.sh dependency)
COPY --from=vale-source /bin/vale /usr/bin/vale

COPY configure-image-base.sh /tmp
RUN bash /tmp/configure-image-base.sh

WORKDIR ${HOME}

COPY install-additional-tools.sh /tmp
RUN bash /tmp/install-additional-tools.sh

WORKDIR $WORKSPACE_DIR_NAME

USER ${WORKSPACE_USER}

ARG GITLAB_ROOT_PASSWORD=5iveL!fe
COPY --chown=${WORKSPACE_USER} bootstrap-remote-development-image.sh /tmp
RUN bash /tmp/bootstrap-remote-development-image.sh

COPY entrypoint.sh /tmp
ENTRYPOINT ["/tmp/entrypoint.sh"]
