class RemoveLinkBetweenGroupAndShare < ActiveRecord::Migration
  def up
    remove_column :shares, :group_id
  end

  def down
    add_column :shares, :group_id, :integer
  end
end
