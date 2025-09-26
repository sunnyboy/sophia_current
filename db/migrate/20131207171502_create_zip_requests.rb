class CreateZipRequests < ActiveRecord::Migration
  def change
    create_table :zip_requests do |t|
      t.integer :library_id
      t.integer :recipient_id
      t.text :ids, :limit => 4294967295
      t.string :_hash
      t.datetime :finalizing_started_at
      t.datetime :finished_at
      t.datetime :email_sent_at
      t.boolean :failed

      t.timestamps
    end

    add_index :zip_requests, :library_id
    add_index :zip_requests, :recipient_id
    add_index :zip_requests, :_hash


  end
end
