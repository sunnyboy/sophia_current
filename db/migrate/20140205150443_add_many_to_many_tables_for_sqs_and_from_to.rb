class AddManyToManyTablesForSqsAndFromTo < ActiveRecord::Migration
  def change
    create_table :saved_queries_to_contacts, :id => false, :force => true do |t|
      t.integer "contact_id"
      t.integer "saved_query_id"
    end

    create_table :saved_queries_from_contacts, :id => false, :force => true do |t|
      t.integer "contact_id"
      t.integer "saved_query_id"
    end

    add_index :saved_queries_to_contacts,   [:contact_id, :saved_query_id], name: 'sqs_to_index'
    add_index :saved_queries_from_contacts, [:contact_id, :saved_query_id], name: 'sqs_from_index'

    add_index :saved_queries_to_contacts, :contact_id     # ,  name: 'sqs_to_index'
    add_index :saved_queries_to_contacts, :saved_query_id # ,  name: 'sqs_to_index'

    add_index :saved_queries_from_contacts, :contact_id
    add_index :saved_queries_from_contacts, :saved_query_id

  end
end
