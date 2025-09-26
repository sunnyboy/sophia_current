class AddTermsToProjectsCategoriesAndNoFlagsToContacts < ActiveRecord::Migration
  def change
    add_column :saved_queries, :or_no_from, :boolean
    add_column :saved_queries, :or_no_to,   :boolean

    add_column :saved_queries, :project,   :string
    add_column :saved_queries, :category,  :string
  end
end
