---
stage: none
group: unassigned
info: Any user with at least the Maintainer role can merge updates to this content. For details, see https://docs.gitlab.com/development/development_processes/#development-guidelines-review.
title: Managing Go versions
---

## Overview

This document outlines the complete Go version upgrade process for Gitaly, including:

- Identifying all files that need to be updated (go.mod files, CI configuration, README, etc.)
- Understanding dependencies on other repositories (like CNG)
- Prerequisites for adding next versions in the Gitaly config matrix

## List of files to be modified to upgrade the Go version

- `.gitlab-ci.yml` : Updates CI/CD pipeline Go version variables
- `.tool-versions` : Specifies Go version for asdf version manager
- `README.md` : Updates documentation stating minimum Go requirement
- `go.mod` : Main project Go module file

### All tools/*/go.mod files need updates

All tools/*/go.mod files need updates because they're separate Go modules with their own version requirements

#### Development tools files

- `tools/dlv/go.mod`
- `tools/gitaly-init-cgroups/go.mod`
- `tools/go-licenses/go.mod`
- `tools/gocover-cobertura/go.mod`
- `tools/gofumpt/go.mod`
- `tools/goimports/go.mod`
- `tools/golangci-lint/go.mod`
- `tools/gotestsum/go.mod`
- `tools/govulncheck/go.mod`

##### Build tools files

- `tools/protoc-gen-doc/go.mod`
- `tools/protoc-gen-go/go.mod`
- `tools/protoc-gen-go-grpc/go.mod`
- `tools/protolint/go.mod`

## Dependency on other repositories whose files need to be updated

### GitLab Build Images (`gitlab-build-images`)

**Purpose**: Prerequisite for adding Go version to Gitaly matrix. Gitaly can't upgrade until the build infrastructure supports that particular Go version

- `.gitlab/ci/gitaly.images.yml`
- `scripts/lib/custom-docker-build`

### Cloud Native GitLab (`CNG`)

**Purpose**: Prerequisite for updating Go version in Gitaly. CNG must provide Go version runtime environment before Gitaly containers can use it

- `ci_files/variables.yml`
- `gitlab-go/Dockerfile`
- `gitlab-go/Dockerfile.build.ubi`
