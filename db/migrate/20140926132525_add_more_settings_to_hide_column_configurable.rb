class AddMoreSettingsToHideColumnConfigurable < ActiveRecord::Migration
  def change
    add_column :hide_column_configurations, :hide_reference,                 :boolean
    add_column :hide_column_configurations, :hide_size,                      :boolean
    add_column :hide_column_configurations, :hide_total_amount_brutto,       :boolean
    add_column :hide_column_configurations, :hide_total_amount_netto,        :boolean
    add_column :hide_column_configurations, :hide_total_payment_date_amount, :boolean
  end
end
