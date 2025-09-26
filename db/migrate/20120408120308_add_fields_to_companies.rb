class AddFieldsToCompanies < ActiveRecord::Migration
  def change
    add_column :companies, :vat, :string
    add_column :companies, :id_number, :string
    add_index :companies, :vat
  end


end
