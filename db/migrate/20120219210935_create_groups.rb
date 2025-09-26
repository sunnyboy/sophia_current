class CreateGroups < ActiveRecord::Migration
  def change
    create_table :groups do |t|
      t.string :name
      t.integer :company_id
      t.timestamps
    end

    create_table :groups_users, :id => false do |t|
      t.integer :group_id
      t.integer :user_id
    end

    add_index :groups_users, :group_id
    add_index :groups_users, :user_id

  end
end
