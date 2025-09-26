class CreateDeletionRequests < ActiveRecord::Migration
  def change
    create_table :deletion_requests do |t|
      t.integer :document_id
      t.integer :user_id

      t.datetime :created_at
    end

    add_index :deletion_requests, :document_id
    add_index :deletion_requests, :user_id
  end
end
