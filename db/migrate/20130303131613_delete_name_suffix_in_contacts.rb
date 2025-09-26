class DeleteNameSuffixInContacts < ActiveRecord::Migration
  def change
    remove_column :contacts, :name_suffix
  end
end
