class RemoveSavedQueryCategories < ActiveRecord::Migration
  def up
    drop_table :saved_query_categories

    remove_column :saved_query_shares, :saved_query_category_id
  end

  def down
    create_table :saved_query_categories do |t|
      t.string :name
      t.integer :user_id
      t.integer :company_id

    end

    add_column :saved_query_shares, :saved_query_category_id, :integer
  end
end
