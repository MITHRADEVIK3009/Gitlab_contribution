# frozen_string_literal: true

module Gitlab
  module Ci
    module Status
      module Build
        class Validating < Status::Extended
          def illustration
            # TODO - need an illustration here
            {
              image: '',
              size: 'svg-306',
              title: _('This job has not started yet'),
              content: _('This job is being validated. ' \
                         'Job parameters are being validated ' \
                         'against policy dictating runner entity ' \
                         'accesibility for the given job.'
                        )
            }
          end

          def self.matches?(build, _)
            build.validating?
          end
        end
      end
    end
  end
end
