# frozen_string_literal: true

module Releases
  class CreateEvidenceService
    def initialize(release, pipeline: nil)
      @release = release
      @pipeline = pipeline
    end

    def execute
      evidence = release.evidences.build

      associate_packages_with_release

      summary = ::Evidences::EvidenceSerializer.new.represent(evidence, evidence_options) # rubocop: disable CodeReuse/Serializer
      evidence.summary = summary
      # TODO: fix the sha generation https://gitlab.com/groups/gitlab-org/-/epics/3683
      evidence.summary_sha = Gitlab::CryptoHelper.sha256(summary)

      evidence.save!
    end

    private

    attr_reader :release, :pipeline

    def evidence_options
      {
        packages: release.packages
      }
    end

    def associate_packages_with_release
      links_before = release.links.count

      packages = release.packages_by_version

      packages.each do |package|
        package_url = Gitlab::Routing.url_helpers.project_package_url(release.project, package)

        # Skip if a link with this URL already exists
        next if release.links.any? { |link| link.url == package_url }

        # Create a release link for the package
        release.links.create!(
          name: "Package: #{package.name} (#{package.version})",
          url: package_url,
          link_type: :package
        )
      end

      release.links.reset.count - links_before
    end

    def collect_packages_data
      release.packages.map do |package|
        {
          name: package.name,
          version: package.version,
          package_type: package.package_type,
          created_at: package.created_at.iso8601,
          tags: package.tag_names,
          path: package_path(package)
        }
      end
    end

    def package_path(package)
      # Generate the appropriate path for the package
      # This will depend on the package type and how GitLab generates package URLs
      package_path_for(package)
    rescue StandardError
      # Fallback if presenter doesn't have package_path method
      Rails.application.routes.url_helpers.project_package_path(
        release.project,
        package
      )
    end
  end
end

Releases::CreateEvidenceService.prepend_mod_with('Releases::CreateEvidenceService')
