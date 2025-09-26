class CreatePaymentTypes < ActiveRecord::Migration
  def change
    create_table :payment_types do |t|
      t.string :name
      t.integer :library_id

      t.timestamps
    end

    add_index :payment_types, :library_id
  end
end
