class RedoEvents2 < ActiveRecord::Migration
  def up
    add_column :events, :subject_type, :string
    add_column :events, :subject_id, :integer
    add_column :events, :subject_type_copy, :string
    add_column :events, :subject_description, :string

    add_column :events, :_object_type, :string
    add_column :events, :_object_id, :integer
    add_column :events, :_object_type_copy, :string
    add_column :events, :_object_description, :string

    add_column :events, :recipient_type, :string
    add_column :events, :recipient_id, :integer
    add_column :events, :recipient_type_copy, :string
    add_column :events, :recipient_description, :string

    add_column :events, :cause_type, :string
    add_column :events, :cause_id, :integer
    add_column :events, :cause_type_copy, :string
    add_column :events, :cause_description, :string

    add_index :events, :subject_type
    add_index :events, :subject_id

    add_index :events, :_object_type
    add_index :events, :_object_id

    add_index :events, :recipient_type
    add_index :events, :recipient_id

    add_index :events, :cause_type
    add_index :events, :cause_id

  end

  def down
    remove_column :events, :subject_type
    remove_column :events, :subject_id
    remove_column :events, :subject_type_copy
    remove_column :events, :subject_description

    remove_column :events, :object_type
    remove_column :events, :object_id
    remove_column :events, :object_type_copy
    remove_column :events, :object_description

    remove_column :events, :recipient_type
    remove_column :events, :recipient_id
    remove_column :events, :recipient_type_copy
    remove_column :events, :recipient_description

    remove_column :events, :cause_type
    remove_column :events, :cause_id
    remove_column :events, :cause_type_copy
    remove_column :events, :cause_description

  end
end
