class CreateHideColumnConfigurations < ActiveRecord::Migration
  def change
    create_table :hide_column_configurations do |t|
      t.string :column_configurable_type
      t.integer :column_configurable_id
      t.integer :library_id
      t.boolean :hide_sender
      t.boolean :hide_recipient
      t.boolean :hide_public_name
      t.boolean :hide_document_date
      t.boolean :hide_project
      t.boolean :hide_category
      t.boolean :hide_imported_at
      t.boolean :hide_secret_access_code
      t.boolean :hide_uploader

    end

    add_index :hide_column_configurations, :column_configurable_type, name: 'idx_hcc_type'
    add_index :hide_column_configurations, :library_id, name: 'idx_hcc_library'
    add_index :hide_column_configurations, [:column_configurable_type, :column_configurable_id], name: 'idx_hcc_type_id'
  end
end
