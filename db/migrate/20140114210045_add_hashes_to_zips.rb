class AddHashesToZips < ActiveRecord::Migration
  def change
    add_column :zip_requests, :size, :integer, :limit => 8
    add_column :zip_requests, :ids_hash, :string
    add_column :zip_requests, :versions_hash, :string
    add_column :zip_requests, :last_downloaded_at, :datetime

    add_column :zip_requests, :deleted_at, :datetime

    add_index :zip_requests, :ids_hash
    add_index :zip_requests, :versions_hash

    add_column :zip_request_download_files, :version, :integer

  end
end
