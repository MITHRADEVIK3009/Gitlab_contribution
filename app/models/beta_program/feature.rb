# frozen_string_literal: true

module BetaProgram
  class Feature < ::BetaProgram::BaseRecord
    belongs_to :user, optional: true
    belongs_to :group, optional: true
    belongs_to :project, optional: true

    validates :feature_id, presence: true
    validate :subject_check
    validate :subject_feature_uniq_check

    def information
      ::BetaProgram::FeaturesFinder.all_features[feature_id]
    end

    private

    def subject_check
      non_blank = [user_id, project_id, group_id].map(&:present?).count(true)
      return errors.add(:base, 'User or project or group must be present') if non_blank == 0

      errors.add(:base, 'Only single subject (user, group or project) must be present') if non_blank > 1
    end

    def subject_feature_uniq_check
      subject_key = %w[user_id project_id group_id].find { |attr| self[attr].present? }
      subject_value = self[subject_key]
      return if self.class.where(:feature_id => feature_id, subject_key => subject_value).where.not(id: id).none?

      errors.add(subject_key, 'with such feature_id already exists')
    end
  end
end
