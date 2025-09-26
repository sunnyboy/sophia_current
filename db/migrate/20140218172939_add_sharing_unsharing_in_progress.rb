class AddSharingUnsharingInProgress < ActiveRecord::Migration
  def up
    add_column :saved_query_shares, :sharing_unsharing_in_progress, :datetime
  end

  def down
    remove_column :saved_query_shares, :sharing_unsharing_in_progress
  end
end
