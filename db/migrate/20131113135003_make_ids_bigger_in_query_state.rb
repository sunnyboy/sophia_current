class MakeIdsBiggerInQueryState < ActiveRecord::Migration
  def up
    change_column :grid_states, :ids, :text, :limit => 4294967295
  end

  def down
    change_column :grid_states, :ids, :text
  end
end
