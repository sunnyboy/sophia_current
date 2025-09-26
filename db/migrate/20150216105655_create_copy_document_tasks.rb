class CreateCopyDocumentTasks < ActiveRecord::Migration
  def change
    create_table :copy_document_tasks do |t|
      t.integer  :copy_task_id
      t.integer  :document_id
      t.datetime :started_at
      t.datetime :finished_at
    end

    add_index :copy_document_tasks, :copy_task_id
    add_index :copy_document_tasks, :document_id

  end
end
