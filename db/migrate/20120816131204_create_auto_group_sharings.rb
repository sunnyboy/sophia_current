class CreateAutoGroupSharings < ActiveRecord::Migration
  def change
    create_table :auto_group_sharings do |t|
      t.integer :employment_id
      t.integer :group_id
    end
  end
end
