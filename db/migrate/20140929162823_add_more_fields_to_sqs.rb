class AddMoreFieldsToSqs < ActiveRecord::Migration
  def change
    add_column :saved_queries, :reference, :string

    add_column :saved_queries, :size_from, :decimal, precision: 10, scale: 2
    add_column :saved_queries, :size_to,   :decimal, precision: 10, scale: 2

    add_column :saved_queries, :total_amount_brutto_from, :decimal, precision: 10, scale: 2
    add_column :saved_queries, :total_amount_brutto_to,   :decimal, precision: 10, scale: 2

    add_column :saved_queries, :total_amount_netto_from, :decimal, precision: 10, scale: 2
    add_column :saved_queries, :total_amount_netto_to,   :decimal, precision: 10, scale: 2

    add_column :saved_queries, :total_payment_date_amount_from, :decimal, precision: 10, scale: 2
    add_column :saved_queries, :total_payment_date_amount_to,   :decimal, precision: 10, scale: 2
  end
end
