class AddTagsManyToManyToSqs < ActiveRecord::Migration
  def change
    create_table "saved_queries_tags", :id => false, :force => true do |t|
      t.integer "tag_id"
      t.integer "saved_query_id"
    end
    add_column :saved_queries, :or_no_tag, :boolean
    add_column :saved_queries, :tag, :string
  end
end
