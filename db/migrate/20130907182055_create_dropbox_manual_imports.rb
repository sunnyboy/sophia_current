class CreateDropboxManualImports < ActiveRecord::Migration
  def change
    create_table :dropbox_manual_imports do |t|
      t.integer :user_id
      t.text :state
      t.text :struct
      t.integer :library_id

      t.timestamps
    end
  end
end
