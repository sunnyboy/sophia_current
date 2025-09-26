class AddMoreToSqs < ActiveRecord::Migration
  def change
    add_column :saved_queries, :filled, :string
    add_column :saved_queries, :booked, :string
    add_column :saved_queries, :paid,   :string
  end
end
