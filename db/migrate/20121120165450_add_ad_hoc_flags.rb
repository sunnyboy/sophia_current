class AddAdHocFlags < ActiveRecord::Migration
  def change
    add_column :users,  :ad_hoc, :boolean, :default => false
    add_column :shares, :ad_hoc, :boolean, :default => false
    add_column :shares, :ad_hoc_code, :string

    add_index :users,   :ad_hoc
    add_index :shares,  :ad_hoc
  end

end
