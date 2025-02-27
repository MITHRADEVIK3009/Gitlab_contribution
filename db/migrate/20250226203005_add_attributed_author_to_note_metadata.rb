# frozen_string_literal: true

class AddAttributedAuthorToNoteMetadata < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!

  milestone '17.10'

  def up
    with_lock_retries do
      add_column :note_metadata, :attributed_author_name, :text, if_not_exists: true
      add_column :note_metadata, :attributed_author_email, :text, if_not_exists: true
    end

    add_text_limit :note_metadata, :attributed_author_name, 255
    add_text_limit :note_metadata, :attributed_author_email, 255
  end

  def down
    remove_column :note_metadata, :attributed_author_name, if_exists: true
    remove_column :note_metadata, :attributed_author_email, if_exists: true
  end
end
