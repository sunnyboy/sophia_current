class AddAdHocFlagToSqShares < ActiveRecord::Migration
  def change
    add_column :saved_query_shares, :ad_hoc, :boolean
  end
end
