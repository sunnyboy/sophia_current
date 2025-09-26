class AddDeletionRequestsToSqs < ActiveRecord::Migration
  def change
    add_column :saved_queries, :explicit_deletion_request_present, :boolean
    add_column :saved_queries, :move_deletion_request_present,     :boolean
  end
end
