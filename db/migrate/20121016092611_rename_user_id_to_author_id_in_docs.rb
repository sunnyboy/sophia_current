class RenameUserIdToAuthorIdInDocs < ActiveRecord::Migration
  def change
    rename_column :documents, :user_id, :author_id
  end

end
