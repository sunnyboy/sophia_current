class AddThumbnailGenerationFlag < ActiveRecord::Migration
  def change
    add_column :documents,         :thumbnail_generation_error, :boolean, :default => false
    add_column :document_versions, :thumbnail_generation_error, :boolean, :default => false
  end
end
