class RemoveIrrelevantFieldsFromDocuments < ActiveRecord::Migration
  def up
    remove_column :documents, :amount

    remove_column :documents, :amount_netto
    remove_column :documents, :amount_vat

    remove_column :documents, :currency_netto
    remove_column :documents, :currency_vat

    add_column :documents, :total_payment_date_amount, :decimal, :precision => 8, :scale => 2
    add_column :documents, :total_amount_brutto, :decimal, :precision => 8, :scale => 2
    add_column :documents, :total_amount_netto, :decimal, :precision => 8, :scale => 2
  end

  def down
    add_column :documents, :amount, :decimal

    add_column :documents, :amount_netto, :decimal
    add_column :documents, :amount_vat, :decimal

    add_column :documents, :currency_netto, :string
    add_column :documents, :currency_vat,   :string

    remove_column :documents, :total_payment_date_amount
    remove_column :documents, :total_amount_brutto
    remove_column :documents, :total_amount_netto

  end
end
