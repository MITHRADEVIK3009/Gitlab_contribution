#!/bin/sh
echo "$(date -Iseconds): ----------------------------------------"
echo "$(date -Iseconds): Starting sshd if it is found..."
sshd_path=$(which sshd)
# Check if sudo is available and works without a password prompt (non-interactive)
if command -v sudo >/dev/null 2>&1 && sudo -n true >/dev/null 2>&1; then
  use_sudo="sudo"
  echo "$(date -Iseconds): 'sudo' is available and doesn't require a password (non-interactive)."
  if ! sudo chmod 600 /etc/ssh/ssh_host_*key; then
    echo "$(date -Iseconds): Failed to update permissions of the private keys with sudo."
  else
    echo "$(date -Iseconds): Updated the permissions of the private keys with sudo."
  fi
else
  use_sudo=""
  echo "$(date -Iseconds): 'sudo' is either not available or requires a password (non-interactive). Not using sudo."
fi
if [ -x "${sshd_path}" ]; then
  echo "$(date -Iseconds): Starting ${sshd_path} on port ${GL_SSH_PORT} with output written to ${GL_WORKSPACE_LOGS_DIR}/start-sshd.log"
  "${use_sudo}" "${sshd_path}" -D -p "${GL_SSH_PORT}" >> "${GL_WORKSPACE_LOGS_DIR}/start-sshd.log" 2>&1 &
else
  echo "$(date -Iseconds): 'sshd' not found in path. Not starting SSH server." >&2
fi
echo "$(date -Iseconds): Finished starting sshd if it is found."
