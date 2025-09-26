class AddTargetDocIdToCopyDocumentTasks < ActiveRecord::Migration
  def change
    add_column :copy_document_tasks, :target_doc_id, :integer
  end
end
