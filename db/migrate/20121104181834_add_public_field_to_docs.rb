class AddPublicFieldToDocs < ActiveRecord::Migration
  def change
    add_column :documents, :public, :boolean, :default => true
  end
end
