class AddLastLibraryToUsers < ActiveRecord::Migration
  def change
    add_column :users, :last_library_id, :integer
  end
end
