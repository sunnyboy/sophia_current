class RenameDocumentTypesToCategories < ActiveRecord::Migration
  def up
    rename_table :document_types_saved_queries, :categories_saved_queries

    rename_column :categories_saved_queries, :document_type_id, :category_id


    rename_table :document_types, :categories

    rename_column :documents, :document_type_id, :category_id

    rename_column :saved_queries, :or_no_document_type, :or_no_category



  end

  def down
    rename_column :categories_saved_queries, :category_id, :document_type_id

    rename_table :categories_saved_queries, :document_types_saved_queries

    rename_column :documents, :category_id, :document_type_id
    rename_table :categories, :document_types

    rename_column :saved_queries, :or_no_category, :or_no_document_type
  end
end
