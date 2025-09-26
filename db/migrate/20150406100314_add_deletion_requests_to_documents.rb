class AddDeletionRequestsToDocuments < ActiveRecord::Migration
  def change
    add_column  :documents, :explicit_deletion_request_present, :boolean
    add_column  :documents, :move_deletion_request_present,     :boolean
  end
end
