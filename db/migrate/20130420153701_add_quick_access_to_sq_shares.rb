class AddQuickAccessToSqShares < ActiveRecord::Migration
  def change
    add_column :saved_query_shares, :quick_access, :boolean
  end
end
