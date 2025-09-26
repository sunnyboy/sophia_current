class CreateDocuments < ActiveRecord::Migration
  def change
    create_table :documents do |t|
      t.string :name
      t.integer :size
      t.string :content_type
      t.integer :user_id
      t.integer :company_id

      t.timestamps
    end
  end
end
