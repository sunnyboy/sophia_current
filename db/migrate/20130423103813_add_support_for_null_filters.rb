class AddSupportForNullFilters < ActiveRecord::Migration
  def change

    add_column :saved_queries, :or_no_project, :boolean

    add_column :saved_queries, :or_no_document_type, :boolean

  end
end
