class AddRoleToInvitation < ActiveRecord::Migration
  def change
    add_column :invitations, :role, :integer
  end
end
