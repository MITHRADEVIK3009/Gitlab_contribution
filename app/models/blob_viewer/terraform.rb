# frozen_string_literal: true

module BlobViewer
  class Terraform < Base
    include Simple
    include ServerSide

    self.extensions = %w[.tf .tfvars]
    self.binary = false
    self.switcher_icon = 'doc-code'
    self.switcher_title = 'Terraform'
  end
end
