class AddLegacyIdsToProjectsAndContacts < ActiveRecord::Migration
  def change
    add_column :projects, :legacy_id, :string
    add_column :contacts, :legacy_id, :string
    add_index :projects, :legacy_id
    add_index :contacts, :legacy_id
  end
end
