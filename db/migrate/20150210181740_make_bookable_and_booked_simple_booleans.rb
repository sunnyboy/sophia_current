class MakeBookableAndBookedSimpleBooleans < ActiveRecord::Migration
  def up
    change_column :saved_queries, :booked,   :boolean
    change_column :saved_queries, :bookable, :boolean
  end

  def down
    change_column :saved_queries, :boolean, :booked
    change_column :saved_queries, :boolean, :bookable
  end
end
