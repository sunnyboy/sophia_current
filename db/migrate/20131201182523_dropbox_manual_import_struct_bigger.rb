class DropboxManualImportStructBigger < ActiveRecord::Migration
  def up
    change_column :dropbox_manual_imports, :struct, :text, :limit => 4294967295
  end

  def down
    change_column :dropbox_manual_imports, :struct, :text
  end
end
