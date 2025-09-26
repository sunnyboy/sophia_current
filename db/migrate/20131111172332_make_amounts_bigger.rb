class MakeAmountsBigger < ActiveRecord::Migration
  def up
    change_column :documents, :total_payment_date_amount, :decimal, :precision => 10, :scale => 2
    change_column :documents, :total_amount_brutto, :decimal, :precision => 10, :scale => 2
    change_column :documents, :total_amount_netto, :decimal, :precision => 10, :scale => 2

    change_column :document_amounts, :amount, :decimal, :precision => 10, :scale => 2
    change_column :document_amounts, :netto, :decimal, :precision => 10, :scale => 2
  end

  def down
    change_column :documents, :total_payment_date_amount, :decimal, :precision => 8, :scale => 2
    change_column :documents, :total_amount_brutto, :decimal, :precision => 8, :scale => 2
    change_column :documents, :total_amount_netto, :decimal, :precision => 8, :scale => 2

    change_column :document_amounts, :amount, :decimal, :precision => 8, :scale => 2
    change_column :document_amounts, :netto, :decimal, :precision => 8, :scale => 2

  end
end
