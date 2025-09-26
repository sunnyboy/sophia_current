class AddBodyOfDocumentIndexedToDocVersions < ActiveRecord::Migration
  def change
    add_column :document_versions, :body_of_document_indexed, :boolean
  end
end
