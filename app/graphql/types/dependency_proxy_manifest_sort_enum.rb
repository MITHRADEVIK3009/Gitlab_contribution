# frozen_string_literal: true

module Types
    class DependencyProxyManifestSortEnum < SortEnum
      graphql_name 'DependencyProxyManifestSort'
      description 'Values for sorting dependency proxy manifests'
  
      value 'NAME_ASC', 'Name by ascending order.', value: :name_asc
      value 'NAME_DESC', 'Name by descending order.', value: :name_desc
      value 'VERSION_ASC', 'Version by ascending order', value: :version_asc
      value 'VERSION_DESC', 'Version by descending order', value: :version_desc
    end
  end
  