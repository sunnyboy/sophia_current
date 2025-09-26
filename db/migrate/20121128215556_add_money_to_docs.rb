class AddMoneyToDocs < ActiveRecord::Migration
  def change
    add_column :documents, :amount,    :decimal, :precision => 8, :scale => 2
    add_column :documents, :currency, :string
  end
end
