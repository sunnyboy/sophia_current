class CreateShares < ActiveRecord::Migration
  def change
    create_table :shares do |t|
      t.integer :document_id
      t.integer :user_id
      t.integer :share_owner_id
      t.text    :message
      t.boolean :implicit, :default => false

      t.timestamps
    end

    add_index :shares, :document_id
    add_index :shares, :implicit
    add_index :shares, :user_id
    add_index :shares, :share_owner_id
  end
end
