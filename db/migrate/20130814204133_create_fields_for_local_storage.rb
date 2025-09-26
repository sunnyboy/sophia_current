class CreateFieldsForLocalStorage < ActiveRecord::Migration
  def change
    add_column :documents,         :local_thumbnails, :boolean
    add_column :document_versions, :local_thumbnails, :boolean

    add_column :documents,         :local_secure_path_prefix, :string
    add_column :document_versions, :local_secure_path_prefix, :string
  end
end
