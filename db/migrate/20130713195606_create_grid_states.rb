class CreateGridStates < ActiveRecord::Migration
  def change
    create_table :grid_states do |t|
      t.integer :employment_id
      t.text :fullpath
      t.string :fullpath_hash
      t.text :sql
      t.string :sql_hash
      t.text :ids
      t.string :ids_hash

      t.datetime :last_accessed_at

      t.timestamps
    end

    add_index :grid_states, :ids_hash
    add_index :grid_states, :fullpath_hash
    add_index :grid_states, :sql_hash
    add_index :grid_states, :employment_id
  end
end
