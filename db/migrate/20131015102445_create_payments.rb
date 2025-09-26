class CreatePayments < ActiveRecord::Migration
  def change
    create_table :payments do |t|
      t.integer :payment_type_id
      t.date :paid_on
      t.decimal :amount
      t.string :note
      t.integer :document_id

      t.timestamps
    end

    add_index :payments, :document_id
    add_index :payments, :payment_type_id
  end
end
