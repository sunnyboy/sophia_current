class MakeContactsProjectsAndDocumentTypesParanoid < ActiveRecord::Migration
  def change
    add_column :projects, :deleted_at, :datetime
    add_column :document_types, :deleted_at, :datetime
    add_column :contacts, :deleted_at, :datetime
  end
end
