class RemoveAccounts < ActiveRecord::Migration
  def up
    drop_table :accounts
  end

  def down
    create_table :accounts do |t|
      t.string :code
      t.string :name
      t.integer :saldo
      t.string :currency
      t.integer :user_id

      t.timestamps
    end
  end
end
