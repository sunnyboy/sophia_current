class CreateDropboxAutoImports < ActiveRecord::Migration
  def change
    create_table :dropbox_auto_imports do |t|
      t.integer :dropbox_account_id

      t.timestamps
    end
  end
end
