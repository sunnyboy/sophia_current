class ActionInEventsIsAString < ActiveRecord::Migration
  def up
    change_column :events, :action, :string
  end

  def down
    change_column :events, :action, :integer
  end
end
