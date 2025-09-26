class AddPublicNameToDocumentVersions < ActiveRecord::Migration
  def change
    add_column :document_versions, :public_name, :string
  end
end
