class AddKindToDocument < ActiveRecord::Migration
  def change
    add_column :documents, :project_id, :integer
    add_column :documents, :document_type_id, :integer
    add_column :documents, :sender_id, :integer
    add_column :documents, :recipient_id, :integer
    add_column :documents, :document_date, :date
  end
end
