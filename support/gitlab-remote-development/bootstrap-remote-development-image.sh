#!/usr/bin/env bash

set -xeuo pipefail
IFS=$'\n\t'
TOOL_VERSION_MANAGER=${TOOL_VERSION_MANAGER:-mise}

clone_gdk() {
  echo "# --- Clone GDK ---"
  sudo chown -R ${WORKSPACE_USER}:${WORKSPACE_USER} "${WORKSPACE_DIR_NAME}"
  cd "${WORKSPACE_DIR_NAME}"
  git clone https://gitlab.com/gitlab-org/gitlab-development-kit.git
}

configure_dependency_tooling() {
  echo "# --- Configure dependency tooling ---"
  if [[ "${TOOL_VERSION_MANAGER}" == "mise" ]]; then
    cat << EOF > "./gdk.yml"
---
asdf:
  opt_out: true
mise:
  enabled: true
EOF
  else
    echo "asdf is unsupported in workspaces"
    exit 1
  fi
}

configure_gdk() {
  echo "# --- Configure GDK ---"
  cd "${WORKSPACE_DIR_NAME}/gitlab-development-kit"

  # Set remote origin URL if available
  if [[ -n "${GIT_REMOTE_ORIGIN_URL:-}" ]]; then
    git remote set-url origin "${GIT_REMOTE_ORIGIN_URL}.git"
    git fetch
  fi

  [[ -n "${GIT_CHECKOUT_BRANCH:-}" ]] && git checkout "${GIT_CHECKOUT_BRANCH}"

  configure_dependency_tooling

  make bootstrap

  eval "$(~/.local/bin/mise activate bash --shims)"
  mise settings add idiomatic_version_file_enable_tools "[]"

  configure_rails
  configure_go_projects
  cat gdk.yml
}

configure_rails() {
  echo "# --- Configure Rails settings ---"
  # Disable bootsnap as it can cause temporary/cache files to remain, resulting
  # in Docker image creation to fail.
  gdk config set gitlab.rails.bootsnap false
  gdk config set gitlab.rails.port 443
  gdk config set gitlab.rails.https.enabled true
  gdk config set webpack.enabled false
  gdk config set vite.enabled true
  gdk config set vite.hot_module_reloading false
  gdk config set telemetry.environment remote-development
}

configure_go_projects() {
  echo "# --- Configure Go projects ---"
  gdk config set gitaly.skip_compile true
  gdk config set gitlab_shell.skip_compile true
  gdk config set workhorse.skip_compile true
}

install_gdk() {
  echo "# --- Install GDK ---"
  gdk install shallow_clone=true
  gdk stop || true
  GDK_KILL_CONFIRM=true gdk kill || true
  ps -ef || true
  mv gitlab/config/secrets.yml .
  rm -rf gitlab/ tmp/ || true
  git restore tmp
  sudo cp ./support/completions/gdk.bash "/etc/profile.d/90-gdk.sh"
  gdk config set gitlab.rails.bootsnap true
  cd "${WORKSPACE_DIR_NAME}"

  # Set up a symlink in order to have our .tool-versions as defaults.
  # A symlink ensures that it'll work even after a gdk update.
  ln -s "${WORKSPACE_DIR_NAME}/gitlab-development-kit/.tool-versions" "${HOME}/.tool-versions"
}

set_permissions() {
  sudo chgrp -R 0 "${WORKSPACE_DIR_NAME}"
  sudo chmod -R g=u "${WORKSPACE_DIR_NAME}"
  sudo chmod g-w "${WORKSPACE_DIR_NAME}/gitlab-development-kit/postgresql/data"
}

cleanup() {
  echo "# --- Cleanup build caches ---"
  # Logged issue https://gitlab.com/gitlab-org/gitaly/-/issues/5459 to provide make
  # target in Gitaly to clean this up reliably
  sudo rm -rf "${WORKSPACE_DIR_NAME}/gitlab-development-kit/gitaly/_build/deps/libgit2/source"
  sudo rm -rf "${WORKSPACE_DIR_NAME}/gitlab-development-kit/gitaly/_build/cache"
  sudo rm -rf "${WORKSPACE_DIR_NAME}/gitlab-development-kit/gitaly/_build/deps"
  sudo rm -rf "${WORKSPACE_DIR_NAME}/gitlab-development-kit/gitaly/_build/intermediate"
  sudo rm -rf /tmp/*
}

clone_gdk
configure_gdk
install_gdk
set_permissions
cleanup
