class AddIndexingRelatedFields < ActiveRecord::Migration
  def up
    add_column :documents, :last_indexed_at, :datetime
    add_column :document_versions, :last_indexed_at, :datetime

    add_column :libraries, :indexing_setup, :datetime
  end

  def down
    remove_column :documents, :last_indexed_at
    remove_column :document_versions, :last_indexed_at

    remove_column :libraries, :indexing_setup
  end
end
