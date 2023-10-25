# frozen_string_literal: true

module Ci
  class TagMutation < Ci::ApplicationRecord
    include Ci::Partitionable

    self.primary_key = "tag_mutation_id"

    belongs_to :job, class_name: 'Ci::Build'
    belongs_to :reason, class_name: "Ci::AdmissionStatus"

    acts_as_taggable :added_tags, :removed_tags, :old_tags

    validates :reason, presence: true

    def restore_tags
      old_tags_list
    end

    def cache_old_tags(tag_list: :no_tags)
      update_tag_list(old_tags_list, tag_list)
    end

    def update_added_tags(tag_list: :no_tags)
      update_tag_list(added_tags_list, tag_list)
    end

    def update_removed_tags(tag_list: :no_tags)
      update_tag_list(removed_tags_list, tag_list)
    end

    def update_tag_list(_tag_list, tags: :no_tags)
      return if tags == :no_tags

      tags = [tags] unless tags.is_a?(Array)

      _tag_list = tags
    end
  end
end
