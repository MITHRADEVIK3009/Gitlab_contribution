# frozen_string_literal: true

require 'rouge/lexers/terraform'

module BlobViewer
  class Terraform < Base
    include Simple
    include ServerSide

    self.extensions = %w[.tf .tfvars]
    self.binary = false
    self.switcher_icon = 'doc-code'
    self.switcher_title = 'Terraform'

    def lexer
      Rouge::Lexers::Terraform.new
    end
  end
end
