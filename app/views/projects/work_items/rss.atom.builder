# frozen_string_literal: true

# rubocop: disable CodeReuse/ActiveRecord
xml.title   "#{@project.name} work items"
xml.link    href: url_for(safe_params), rel: "self", type: "application/atom+xml"
xml.link    href: project_work_items_url(@project), rel: "alternate", type: "text/html"
xml.id      project_work_items_url(@project)
xml.updated @work_items.first.updated_at.xmlschema if @work_items.reorder(nil).any?

xml << render(partial: 'work_items/work_item', collection: @work_items) if @work_items.reorder(nil).any?
# rubocop: enable CodeReuse/ActiveRecord
