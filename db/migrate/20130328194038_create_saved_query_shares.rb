class CreateSavedQueryShares < ActiveRecord::Migration
  def change
    create_table :saved_query_shares do |t|
      t.text :message
      t.boolean :implicit
      t.integer :saved_query_id
      t.integer :share_owner_id
      t.integer :user_id

      t.timestamps
    end

    add_index :saved_query_shares, :user_id
    add_index :saved_query_shares, :saved_query_id
    add_index :saved_query_shares, :share_owner_id
  end
end
