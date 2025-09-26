class AddFieldsToDocumentTypes < ActiveRecord::Migration
  def change

    add_column :document_types, :code, :string
    add_column :document_types, :description, :string
    add_column :document_types, :note, :text

  end
end
