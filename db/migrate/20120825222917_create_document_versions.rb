class CreateDocumentVersions < ActiveRecord::Migration
  def change
    create_table :document_versions do |t|
      t.string :name
      t.integer :size
      t.string :content_type
      t.integer :version
      t.datetime :created_at
      t.datetime :replaced_at
      t.integer :document_id
    end

    add_index :document_versions, :version
  end
end
