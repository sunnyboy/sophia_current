class CreateDocumentExceptions < ActiveRecord::Migration
  def change
    create_table :document_exceptions do |t|
      t.integer :saved_query_id
      t.integer :document_id
    end

    add_index :document_exceptions, :saved_query_id
    add_index :document_exceptions, :document_id
  end
end
