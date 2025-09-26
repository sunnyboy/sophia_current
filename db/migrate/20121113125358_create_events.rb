class CreateEvents < ActiveRecord::Migration
  def change
    create_table :events do |t|
      t.datetime :created_at
      t.integer :done_by_user_id
      t.integer :action
      t.integer :document_id
      t.integer :user_as_object_id
      t.integer :library_id
    end

    add_index :events, :action
    add_index :events, :done_by_user_id
    add_index :events, :document_id
    add_index :events, :user_as_object_id
    add_index :events, :library_id
  end
end
