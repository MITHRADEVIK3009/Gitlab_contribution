#!/usr/bin/env bash

set -xeuo pipefail
IFS=$'\n\t'
TOOL_VERSION_MANAGER=${TOOL_VERSION_MANAGER:-mise}

clone_gdk() {
  echo "# --- Clone GDK ---"
  sudo mkdir -p /workspace/gitlab
  sudo chown -R gitpod:gitpod /workspace
  cd /workspace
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
    echo "Error: asdf is no longer supported. Please use TOOL_VERSION_MANAGER=mise instead."
    exit 1
  fi
}

configure_gdk() {
  echo "# --- Configure GDK ---"
  cd /workspace/gitlab-development-kit

  # Set remote origin URL if available
  if [[ -n "${GIT_REMOTE_ORIGIN_URL:-}" ]]; then
    git remote set-url origin "${GIT_REMOTE_ORIGIN_URL}.git"
    git fetch
  fi

  [[ -n "${GIT_CHECKOUT_BRANCH:-}" ]] && git checkout "${GIT_CHECKOUT_BRANCH}"

  configure_dependency_tooling

  make bootstrap

  eval "$(~/.local/bin/mise activate bash --shims)"

  if ! mise --version >/dev/null 2>&1; then
    echo "Error: mise is not properly installed or accessible"
    exit 1
  fi
  mise settings add idiomatic_version_file_enable_tools "[]"

  configure_rails
  configure_webpack
  configure_telemetry_platform
  cat gdk.yml
}

configure_rails() {
  echo "# --- Configure Rails settings ---"
  # Disable bootsnap as it can cause temporary/cache files to remain, resulting
  # in Docker image creation to fail.
  gdk config set gitlab.rails.bootsnap false
  gdk config set gitlab.rails.port 443
  gdk config set gitlab.rails.https.enabled true
}

configure_webpack() {
  echo "# --- Configure Webpack settings ---"
  gdk config set webpack.host 127.0.0.1
  gdk config set webpack.live_reload false
  gdk config set webpack.sourcemaps false
}

configure_telemetry_platform() {
  gdk config set telemetry.environment 'gitpod'
}

configure_telemetry() {
  echo "# --- Configure Telemetry settings ---"
  cd "$HOME/gitlab-development-kit"
  gdk telemetry
}

install_gdk() {
  echo "# --- Install GDK ---"
  gdk install blobless_clone=true
  gdk stop || true
  GDK_KILL_CONFIRM=true gdk kill || true
  ps -ef || true
  mv gitlab/config/secrets.yml .
  rm -rf gitlab/ tmp/ || true
  git restore tmp
  cp ./support/completions/gdk.bash "$HOME/.bashrc.d/90-gdk"
  cd /workspace
  mv gitlab-development-kit "$HOME/"

  # Set up a symlink in order to have our .tool-versions as defaults.
  # A symlink ensures that it'll work even after a gdk update.
  ln -s /workspace/gitlab-development-kit/.tool-versions "$HOME/.tool-versions"
}

cleanup() {
  echo "# --- Cleanup apt caches ---"
  sudo apt-get clean -y
  sudo apt-get autoremove -y
  sudo rm -rf /var/cache/apt/* /var/lib/apt/lists/*

  echo "# --- Cleanup build caches ---"
  sudo rm -rf "$HOME/gitlab-development-kit/gitaly/_build/deps/git/source"
  sudo rm -rf "$HOME/gitlab-development-kit/gitaly/_build/deps/libgit2/source"
  sudo rm -rf "$HOME/gitlab-development-kit/gitaly/_build/cache"
  sudo rm -rf "$HOME/gitlab-development-kit/gitaly/_build/deps"
  sudo rm -rf "$HOME/gitlab-development-kit/gitaly/_build/intermediate"
  sudo rm -rf "$HOME/.cache/"
  sudo rm -rf /tmp/*

  # Cleanup temporary build folder
  sudo rm -rf /workspace
}

clone_gdk
configure_gdk
install_gdk
cleanup
configure_telemetry
