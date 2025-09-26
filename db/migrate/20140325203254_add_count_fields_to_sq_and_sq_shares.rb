class AddCountFieldsToSqAndSqShares < ActiveRecord::Migration
  def change
    add_column :saved_queries, :count, :integer
    add_column :saved_query_shares, :count, :integer
  end
end
