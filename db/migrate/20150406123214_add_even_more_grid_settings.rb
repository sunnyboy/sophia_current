class AddEvenMoreGridSettings < ActiveRecord::Migration
  def change
    add_column :hide_column_configurations, :hide_explicit_deletion_request_present, :boolean
    add_column :hide_column_configurations, :hide_move_deletion_request_present,     :boolean
  end
end
