class AddFinalizationFlagToDocuments < ActiveRecord::Migration
  def change
    add_column :documents, :processing_finished_at, :datetime

    add_column :documents, :body_of_document_indexed, :boolean

    execute 'update documents set processing_finished_at = now()'
  end
end
