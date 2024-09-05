# frozen_string_literal: true

require 'fileutils'
require 'net/http'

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

desc 'Update your GDK'
spinner_task update: UPDATE_TASKS.map { |task| "update:#{task}" }

namespace :update do
  Support::Rake::Update.make_tasks.each do |make_task|
    desc "Run `make #{make_task.target}`"
    task "make:#{make_task.target}" do |t|
      t.skip! if make_task.skip?

      success = GDK.make(make_task.target).success?
      raise "make #{make_task.target} failed" unless success
    end
  end

  desc 'Download GraphQL schema'
  task 'graphql' do
    base_dir = GDK.config.gdk_root.join('gitlab', 'tmp', 'tests', 'graphql')
    FileUtils.mkdir_p(base_dir)

    uri = URI.parse("https://gitlab.com/api/v4/projects/gitlab-org%2Fgitlab/jobs/artifacts/master/raw/tmp/tests/graphql/gitlab_schema.graphql?job=graphql-verify")
    response = Net::HTTP.get_response(uri)
    raise "Download of gitlab_schema.graphql: #{response.body}" unless response.is_a?(Net::HTTPSuccess)

    File.write(base_dir.join('gitlab_schema.graphql'), response.body)

    uri = URI.parse("https://gitlab.com/api/v4/projects/gitlab-org%2Fgitlab/jobs/artifacts/master/raw/tmp/tests/graphql/gitlab_schema.json?job=graphql-verify")
    response = Net::HTTP.get_response(uri)
    raise "Download of gitlab_schema.json: #{response.body}" unless response.is_a?(Net::HTTPSuccess)

    File.write(base_dir.join('gitlab_schema.json'), response.body)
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
    make:gitlab-runner-update
  ]
end
