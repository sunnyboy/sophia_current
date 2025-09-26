class CreateDocumentLinks < ActiveRecord::Migration
  def change
    create_table :document_links do |t|
      t.integer :target_document_id
      t.integer :source_document_id
      t.text :comment

      t.timestamps
    end

    add_index :document_links, :target_document_id
    add_index :document_links, :source_document_id

  end
end
