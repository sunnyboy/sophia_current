class CreateZipRequestDownloadFiles < ActiveRecord::Migration
  def change
    create_table :zip_request_download_files do |t|
      t.integer :zip_request_id
      t.integer :document_id
      t.datetime :finished_at
      t.string :full_path_to_downloaded_file
    end

    add_index :zip_request_download_files, :zip_request_id
  end
end
