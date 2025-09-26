class AddFieldsToProject < ActiveRecord::Migration
  def change
    add_column :projects, :code, :string
    add_column :projects, :description, :string
    add_column :projects, :related_subjects, :string
    add_column :projects, :note, :text
  end
end
