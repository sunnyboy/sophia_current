class AddProcessingStatusToFiles < ActiveRecord::Migration
  def change
    add_column :documents, :uploaded_to_remote_storage_at, :datetime
    add_column :documents, :thumbnail_status, :string

    add_column :document_versions, :uploaded_to_remote_storage_at, :datetime
    add_column :document_versions, :thumbnail_status, :string

    remove_column :documents,         :thumbnail_generation_error
    remove_column :document_versions, :thumbnail_generation_error


  end
end
