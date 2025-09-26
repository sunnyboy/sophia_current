class CreateAutoUserSharings < ActiveRecord::Migration
  def change
    create_table :auto_user_sharings do |t|
      t.integer :employment_id
      t.integer :share_to_employment_id
    end
  end
end
