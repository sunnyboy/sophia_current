class AddVisibilityFieldsToEmployment < ActiveRecord::Migration
  def change
    add_column :employments, :qa_visible,      :boolean
    add_column :employments, :filters_visible, :boolean
  end
end
