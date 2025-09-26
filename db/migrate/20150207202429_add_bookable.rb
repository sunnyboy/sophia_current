class AddBookable < ActiveRecord::Migration
  def change

    add_column :documents, :bookable, :boolean

    add_column :hide_column_configurations, :hide_bookable, :boolean

    add_column :saved_queries, :bookable, :string

  end
end
