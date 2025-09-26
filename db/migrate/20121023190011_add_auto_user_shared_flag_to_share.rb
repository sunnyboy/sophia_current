class AddAutoUserSharedFlagToShare < ActiveRecord::Migration
  def change
    add_column :shares, :auto_user_sharing, :boolean, :default => false
  end
end
