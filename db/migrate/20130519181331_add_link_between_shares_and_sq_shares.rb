class AddLinkBetweenSharesAndSqShares < ActiveRecord::Migration

  def change
    add_column :shares, :dynamic_saved_query_share_id, :integer
  end


end
