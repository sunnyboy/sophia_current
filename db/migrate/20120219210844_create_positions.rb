class CreatePositions < ActiveRecord::Migration
  def change
    create_table :positions do |t|
      t.string :code
      t.string :name
      t.text :text
      t.text :note

      t.timestamps
    end
  end
end
