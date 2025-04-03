# frozen_string_literal: true

class AvatarUploader < GitlabUploader
  include UploaderHelper
  include RecordsUploads::Concern
  include ObjectStorage::Concern
  prepend ObjectStorage::Extension::RecordsUploads

  MIME_ALLOWLIST = %w[image/png image/jpeg image/gif image/bmp image/tiff image/vnd.microsoft.icon].freeze

  after :store, :clear_avatar_caches
  after :remove, :clear_avatar_caches

  def exists?
    model.avatar.file && model.avatar.file.present?
  end

  def move_to_store
    false
  end

  def move_to_cache
    false
  end

  def absolute_path
    self.class.absolute_path(upload)
  end

  def mounted_as
    super || 'avatar'
  end

  def content_type_whitelist
    MIME_ALLOWLIST
  end

  def store_ldap_photo(jpeg_photo_data)
    return false if jpeg_photo_data.blank?

    # Create a sanitized file from the binary data
    sanitized_file = CarrierWave::SanitizedFile.new(
      tempfile: StringIO.new(jpeg_photo_data),
      filename: "ldap_avatar_#{SecureRandom.uuid}.jpg",
      content_type: 'image/jpeg'
    )

    # Check if we have an existing file (file is a method from CarrierWave::Uploader::Base)
    # that returns the currently mounted file in this uploader instance
    if file.present?
      # If a file already exists, use the replace method which preserves metadata
      replace_file_without_saving!(sanitized_file)
    else
      # Otherwise use the normal store method for a new file
      store!(sanitized_file)
    end

    true
  rescue StandardError => e
    GitLab::AppLogger.error("Failed to store LDAP photo: #{e.message}")
    false
  end

  private

  def dynamic_segment
    File.join(model.class.underscore, mounted_as.to_s, model.id.to_s)
  end

  def clear_avatar_caches(*)
    return unless model.respond_to?(:verified_emails) && model.verified_emails.any?

    Gitlab::AvatarCache.delete_by_email(*model.verified_emails)
  end
end
