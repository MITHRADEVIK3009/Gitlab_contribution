# frozen_string_literal: true

UPDATE_TASKS = %w[
  make:gdk_bundle_install
  gitlab
  make:platform-update
  make:preflight-checks
  make:preflight-update-checks
  subprojects
  make:unlock-dependency-installers
  make:duo-workflow-service-update
].freeze

MAKE_TARGETS = %w[
  gdk_bundle_install
  gitlab-git-pull
  gitlab-setup
  postgresql
  gitlab-db-migrate
  gitlab/doc/api/graphql/reference/gitlab_schema.json
  platform-update
  preflight-checks
  preflight-update-checks
  gitaly-update
  ensure-databases-setup
  gitlab-shell-update
  unlock-dependency-installers
  gitlab-http-router-update
  gitlab-topology-service-update
  gitlab-docs-update
  gitlab-elasticsearch-indexer-update
  gitlab-k8s-agent-update
  gitlab-pages-update
  gitlab-spamcheck-update
  gitlab-translations-unlock
  gitlab-ui-update
  gitlab-workhorse-update
  gitlab-zoekt-indexer-update
  gitlab-ai-gateway-update
  gitlab-eli5-update
  grafana-update
  jaeger-update
  object-storage-update
  pgvector-update
  zoekt-update
  duo-workflow-service-update
  openbao-update
].freeze

desc 'Update your GDK'
spinner_task update: UPDATE_TASKS.map { |task| "update:#{task}" }

namespace :update do
  MAKE_TARGETS.each do |make_target|
    desc "Run `make #{make_target}`"
    task "make:#{make_target}" do
      success = GDK.make(make_target).success?
      raise "make #{make_target} failed" unless success
    end
  end

  desc nil
  task 'gitlab' => %w[
    make:gitlab-git-pull
    make:gitlab-setup
    make:postgresql
  ]

  desc nil
  multitask 'subprojects' => %w[
    make:gitlab-db-migrate
    make:gitlab/doc/api/graphql/reference/gitlab_schema.json
    make:gitlab-translations-unlock
    make:gitaly-update
    make:ensure-databases-setup
    make:gitlab-shell-update
    make:gitlab-http-router-update
    make:gitlab-topology-service-update
    make:gitlab-docs-update
    make:gitlab-elasticsearch-indexer-update
    make:gitlab-k8s-agent-update
    make:gitlab-pages-update
    make:gitlab-spamcheck-update
    make:gitlab-ui-update
    make:gitlab-workhorse-update
    make:gitlab-zoekt-indexer-update
    make:gitlab-ai-gateway-update
    make:gitlab-eli5-update
    make:grafana-update
    make:jaeger-update
    make:object-storage-update
    make:pgvector-update
    make:zoekt-update
    make:openbao-update
  ]
end
