class ChangeRelationBetweenCompaniesAndUsers < ActiveRecord::Migration
  def up
    remove_column :users, :company_id

    add_column :invitations, :company_id, :integer

    create_table :employments do |t|
      t.integer :user_id
      t.integer :company_id
      t.integer :status
      t.integer :role
    end

    add_index :employments, :company_id
    add_index :employments, :user_id
    add_index :employments, :status
    add_index :employments, :role

  end

  def down
    add_column :users, :company_id, :integer

    remove_column :invitations, :company_id

    drop_table :employments
  end
end
