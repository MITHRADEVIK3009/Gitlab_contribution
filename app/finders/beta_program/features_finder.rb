# frozen_string_literal: true

module BetaProgram
  class FeaturesFinder
    def self.all_features
      @all_features ||= begin
        pairs = Dir[Rails.root.join("config/beta_program/*.yaml")].map do |file_path|
          feature_data = YAML.safe_load(File.read(file_path))
          feature_id = File.basename(file_path).gsub('.yaml', '')
          [feature_id, feature_data]
        end
        pairs.to_h
      end
    end

    def find_for(subject)
      subject_type = subject.class.name.downcase
      list = features_list_for(subject_type)
      existing_list = ::BetaProgram::Feature.where(feature_id: list.keys, "#{subject_type}_id": subject.id).to_a
      list.keys.map do |feature_id|
        existing = existing_list.find { |feature| feature.feature_id == feature_id }
        existing || ::BetaProgram::Feature.new("#{subject_type}_id": subject.id, feature_id: feature_id, enabled: false)
      end
    end

    private

    def features_list_for(subject_type)
      self.class.all_features
        .select { |_id, data| data['toggles_for'].include?(subject_type) }
    end
  end
end
