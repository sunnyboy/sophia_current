class AddMoreTextFieldsToEvents < ActiveRecord::Migration
  def change
    add_column :events, :library_name , :string
    add_column :events, :done_by_user_name , :string
    add_column :events, :user_as_object , :string
  end
end
