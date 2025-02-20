# frozen_string_literal: true

module API
  module Entities
    module ConanPackage
      class ConanRecipeFilesList < Grape::Entity
        expose :recipe_files, merge: true,
          documentation: {
            type: 'object',
            example: '{ "files" : { "conan_sources.tgz" : { }, "conanmanifest.txt" : { }, "conanfile.py" : { } } }'
          }
      end
    end
  end
end
