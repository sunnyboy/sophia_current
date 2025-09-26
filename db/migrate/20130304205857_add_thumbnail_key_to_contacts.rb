class AddThumbnailKeyToContacts < ActiveRecord::Migration
  def change
    add_column :contacts, :thumbnail_key, :string
  end
end
