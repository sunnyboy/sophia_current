class AddFieldsToContacts < ActiveRecord::Migration
  def change

    add_column :contacts, :title, :string
    add_column :contacts, :name_suffix, :string
    add_column :contacts, :note, :text

  end
end
