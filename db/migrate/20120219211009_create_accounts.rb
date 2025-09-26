class CreateAccounts < ActiveRecord::Migration
  def change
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
