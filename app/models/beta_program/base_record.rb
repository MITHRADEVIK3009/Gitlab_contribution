# frozen_string_literal: true

module BetaProgram
  class BaseRecord < ::ApplicationRecord
    self.abstract_class = true
    self.table_name_prefix = 'beta_program_'
  end
end
