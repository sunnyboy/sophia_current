class AddPublicName < ActiveRecord::Migration
  def up
    add_column :documents, :public_name, :string
  end

  def down
    remove_column :documents, :public_name
  end
end
