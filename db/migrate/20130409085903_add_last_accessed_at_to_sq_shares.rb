class AddLastAccessedAtToSqShares < ActiveRecord::Migration
  def change
    add_column :saved_query_shares, :last_accessed_at, :datetime
  end
end
