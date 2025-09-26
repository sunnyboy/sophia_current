class AddImportedAt < ActiveRecord::Migration
  def up
    add_column :saved_queries, :imported_at_from, :date
    add_column :saved_queries, :imported_at_to,   :date
  end
end
