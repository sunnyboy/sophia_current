class RemoveOldPaidDate < ActiveRecord::Migration
  def up
    remove_column :documents, :paid_date
  end

  def down
    add_column :documents, :paid_date, :date
  end
end
