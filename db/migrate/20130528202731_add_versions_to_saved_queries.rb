class AddVersionsToSavedQueries < ActiveRecord::Migration
  def change
    add_column :saved_queries, :version, :integer
  end
end
