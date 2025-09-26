class AddTableIngeritanceToDocs < ActiveRecord::Migration
  def change
    add_column :documents, :type, :string
    add_index :documents, :type
  end
end
