class MakeLastPageBeforeSignOutBigger < ActiveRecord::Migration
  def up
    change_column :users, :last_page_before_sign_out, :text
  end

  def down
    change_column :users, :last_page_before_sign_out, :string
  end
end
