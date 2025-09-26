class AddMoreLinksToShares < ActiveRecord::Migration
  def change
    add_column :shares, :group_id, :integer
    add_column :shares, :auto_group_sharing_id, :integer
  end
end
