# frozen_string_literal: true

class SetCiBuildDescriptionFieldLengthTo128 < Gitlab::Database::Migration[2.1]
  disable_ddl_transaction!

  def up
    execute 'ALTER TABLE ci_builds ALTER COLUMN description TYPE varchar(128)'
  end

  def down
    # noop
  end
end
