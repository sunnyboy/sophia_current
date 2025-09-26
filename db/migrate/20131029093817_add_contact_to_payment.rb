class AddContactToPayment < ActiveRecord::Migration
  def change
    add_column :payments, :contact_id, :integer
  end
end
