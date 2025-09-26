class AddDynamicToSavedQueryShares < ActiveRecord::Migration
  def change
    add_column :saved_query_shares, :dynamic, :boolean
  end
end
