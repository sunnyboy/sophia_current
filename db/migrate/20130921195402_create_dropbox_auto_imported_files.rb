class CreateDropboxAutoImportedFiles < ActiveRecord::Migration
  def change
    create_table :dropbox_auto_imported_files do |t|
      t.integer :dropbox_auto_import_id
      t.integer :document_id
      t.string :name
      t.string :path
      t.integer :library_id

      t.timestamps
    end
  end
end
