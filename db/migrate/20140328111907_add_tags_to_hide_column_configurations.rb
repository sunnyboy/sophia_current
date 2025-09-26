class AddTagsToHideColumnConfigurations < ActiveRecord::Migration
  def change
    add_column :hide_column_configurations,  :hide_tag, :boolean
  end
end
