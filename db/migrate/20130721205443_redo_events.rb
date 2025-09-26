class RedoEvents < ActiveRecord::Migration
  def up
    remove_column :events, :done_by_user_id
    remove_column :events, :document_id
    remove_column :events, :user_as_object_id
    remove_column :events, :document_name
    remove_column :events, :done_by_user_name
    remove_column :events, :user_as_object
    remove_column :events, :version
    remove_column :events, :document_public_name
  end

  def down
    add_column :events, :done_by_user_id, :integer
    add_column :events, :document_id, :integer
    add_column :events, :user_as_object_id, :integer
    add_column :events, :document_name, :string
    add_column :events, :done_by_user_name, :string
    add_column :events, :user_as_object, :string
    add_column :events, :version, :integer
    add_column :events, :document_public_name, :string

  end
end
