class CreateTelephones < ActiveRecord::Migration
  def change
    create_table :telephones do |t|
      t.string :tag
      t.string :number
      t.integer :callable_id
      t.string :callable_type

      t.timestamps
    end

    add_index :telephones, :tag
    add_index :telephones, [:callable_type, :callable_id]
  end
end
