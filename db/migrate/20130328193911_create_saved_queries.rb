class CreateSavedQueries < ActiveRecord::Migration
  def change
    create_table :saved_queries do |t|
      t.string :name

      t.string :from
      t.string :to
      t.string :public_name
      t.date :date_from
      t.date :date_to
      t.string :owner
      t.integer :company_id

      t.timestamps
    end

    create_table :documents_saved_queries, :id => false, :force => true do |t|
      t.integer "document_id"
      t.integer "saved_query_id"
    end

    create_table :projects_saved_queries, :id => false, :force => true do |t|
      t.integer "project_id"
      t.integer "saved_query_id"
    end

    create_table :document_types_saved_queries, :id => false, :force => true do |t|
      t.integer "document_type_id"
      t.integer "saved_query_id"
    end

    add_index :documents_saved_queries, [:document_id, :saved_query_id]

    add_index :projects_saved_queries, [:project_id, :saved_query_id]
    add_index :document_types_saved_queries, [:document_type_id, :saved_query_id], :name => 'doc_types_sq'

    add_index :saved_queries, :company_id
  end
end
