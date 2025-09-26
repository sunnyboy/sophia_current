class CreateInvitations < ActiveRecord::Migration
  def change
    create_table :invitations do |t|
      t.string :code
      t.string :name
      t.string :email
      t.integer :invited_by_id
      t.integer :invitee_id
      t.datetime :arrived_to_site_at
      t.datetime :completed_at

      t.timestamps
    end

    add_index :invitations, :code
  end
end
