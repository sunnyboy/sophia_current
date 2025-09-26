class AddAdHocCodeToSqShares < ActiveRecord::Migration
  def change
    add_column :saved_query_shares, :ad_hoc_code, :string
  end
end
