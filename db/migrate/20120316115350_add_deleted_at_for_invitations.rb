class AddDeletedAtForInvitations < ActiveRecord::Migration
  def change
    add_column :invitations, :deleted_at, :datetime
  end
end
