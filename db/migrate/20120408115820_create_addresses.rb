class CreateAddresses < ActiveRecord::Migration
  def change
    create_table :addresses do |t|
      t.string :tag
      t.string :street
      t.string :number
      t.string :postcode
      t.string :place
      t.string :country
      t.integer :locatable_id
      t.string :locatable_type

      t.timestamps
    end

    add_index :addresses, [:locatable_type, :locatable_id]
  end
end
