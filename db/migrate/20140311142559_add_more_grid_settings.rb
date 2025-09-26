class AddMoreGridSettings < ActiveRecord::Migration
  def change
    add_column :hide_column_configurations, :hide_filled, :boolean
    add_column :hide_column_configurations, :hide_paid,   :boolean
    add_column :hide_column_configurations, :hide_booked, :boolean
  end
end
