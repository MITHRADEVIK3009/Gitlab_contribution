# frozen_string_literal: true

module BlobViewer
  class Citation < Base
    include Auxiliary
    include Static

    self.partial_name = 'citation'
    self.file_types = %i[citation]
    self.binary = false

    def citation
      project.repository.citation
    end

    def render_error
      return if citation

      :unknown_citation
    end
  end
end
