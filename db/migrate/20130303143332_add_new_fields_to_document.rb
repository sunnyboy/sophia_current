class AddNewFieldsToDocument < ActiveRecord::Migration
  def change

    add_column :documents, :time_hours, :integer
    add_column :documents, :time_minutes, :integer

    add_column :documents, :delivery_date, :date
    add_column :documents, :paid_date, :date

    add_column :documents, :amount_netto, :decimal
    add_column :documents, :amount_vat, :decimal

    add_column :documents, :currency_netto, :string
    add_column :documents, :currency_vat,   :string

    add_column :documents, :reference, :string
    add_column :documents, :booking_reference, :string

  end
end
