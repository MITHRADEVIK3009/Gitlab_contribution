# frozen_string_literal: true

UPDATE_TASKS = %w[
  start-task
  gdk_bundle_install
  gitlab-update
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
  openbao-update
  post-update-task
].freeze

desc 'Update your GDK'
task update: UPDATE_TASKS.map { |task| "update:#{task}" }

namespace :update do
  UPDATE_TASKS.each do |make_target|
    desc "Run `make #{make_target}`"
    task make_target do
      success = GDK.make(make_target).success?
      raise "make #{make_target} failed" unless success
    end
  end
end
