# frozen_string_literal: true

require 'fileutils'

module Support
  module Rake
    class Reconfigure
      CORE_TARGETS = %w[
        Procfile
        jaeger-setup
        postgresql
        openssh-setup
        nginx-setup
        registry-setup
        elasticsearch-setup
        gitlab-runner-setup
        runner-setup
        geo-config
        gitlab-topology-service-setup
        gitlab-http-router-setup
        gitlab-docs-setup
        gitlab-docs-hugo-setup
        gitlab-observability-backend-setup
        gitlab-elasticsearch-indexer-setup
        gitlab-k8s-agent-setup
        gitlab-pages-setup
        gitlab-ui-setup
        gitlab-zoekt-indexer-setup
        grafana-setup
        object-storage-setup
        openldap-setup
        pgvector-setup
        prom-setup
        snowplow-micro-setup
        zoekt-setup
        duo-workflow-service-setup
        duo-workflow-executor-setup
        postgresql-replica-setup
        postgresql-replica-2-setup
        openbao-setup
        siphon-setup
        gdk-reconfigure-task
      ].freeze

      def self.make_tasks
        CORE_TARGETS.map { |target| make_task(target) }
      end

      def self.make_task(target, enabled: true)
        MakeTask.new(target: target, enabled: enabled)
      end
    end
  end
end
