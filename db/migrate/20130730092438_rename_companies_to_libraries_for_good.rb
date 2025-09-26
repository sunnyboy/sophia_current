class RenameCompaniesToLibrariesForGood < ActiveRecord::Migration
  def up
    rename_table :companies, :libraries

    rename_column :contacts, :company_id, :library_id
    rename_column :document_types, :company_id, :library_id
    rename_column :documents, :company_id, :library_id
    rename_column :employments, :company_id, :library_id
    rename_column :groups, :company_id, :library_id
    rename_column :invitations, :company_id, :library_id
    rename_column :projects, :company_id, :library_id
    rename_column :saved_queries, :company_id, :library_id
    rename_column :saved_query_categories, :company_id, :library_id
  end

  def down
    rename_table :libraries, :companies

    rename_column :contacts, :library_id, :company_id
    rename_column :document_types, :library_id, :company_id
    rename_column :documents, :library_id, :company_id
    rename_column :employments, :library_id, :company_id
    rename_column :groups, :library_id, :company_id
    rename_column :invitations, :library_id, :company_id
    rename_column :projects, :library_id, :company_id
    rename_column :saved_queries, :library_id, :company_id
    rename_column :saved_query_categories, :library_id, :company_id
  end
end
