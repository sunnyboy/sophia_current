class CreateSqBasedDocumentExceptions < ActiveRecord::Migration
  def change
    create_table :sq_share_based_document_exceptions do |t|
      t.integer :saved_query_share_id
      t.integer :document_id
    end

    add_index :sq_share_based_document_exceptions, :saved_query_share_id
    add_index :sq_share_based_document_exceptions, :document_id
  end
end
