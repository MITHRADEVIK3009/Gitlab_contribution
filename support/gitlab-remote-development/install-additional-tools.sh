#!/usr/bin/env bash

set -xeuo pipefail
IFS=$'\n\t'

setup_ssh() {
  # Install sshd
  apt-get update
  apt-get upgrade -y
  apt-get install -y openssh-server

  # Permit empty passwords
  sed -i 's/nullok_secure/nullok/' /etc/pam.d/common-auth
  echo "PermitEmptyPasswords yes" >> /etc/ssh/sshd_config

  # Create privilege separation directory
  mkdir /run/sshd

  # Create host keys and set permissions
  ssh-keygen -A
  chmod 775 /etc/ssh/ssh_host_rsa_key
  chmod 775 /etc/ssh/ssh_host_ecdsa_key
  chmod 775 /etc/ssh/ssh_host_ed25519_key

  # Give access to /etc/shadow for login
  chmod 775 /etc/shadow
}

setup_docker() {
  # Add Docker's official GPG key:
  sudo apt-get update
  sudo apt-get install ca-certificates curl
  sudo install -m 0755 -d /etc/apt/keyrings
  sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
  sudo chmod a+r /etc/apt/keyrings/docker.asc

  # Add the repository to Apt sources:
  echo \
    "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu \
    $(. /etc/os-release && echo "${UBUNTU_CODENAME:-$VERSION_CODENAME}") stable" | \
    sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
  sudo apt-get update

  sudo apt-get install -y --no-install-suggests --no-install-recommends docker-ce docker-ce-cli containerd.io
  sudo usermod -aG docker gitlab-workspaces
}

setup_ssh
setup_docker
