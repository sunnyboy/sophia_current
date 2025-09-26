class MakeContentABlob < ActiveRecord::Migration
  def up
    change_column :file_contents, :content, :binary, :limit => 10.megabyte
  end

  def down
    change_column :file_contents, :content, :text
  end
end
