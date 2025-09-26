class CreateEmails < ActiveRecord::Migration
  def change
    create_table :emails do |t|
      t.string :email
      t.integer :emailable_id
      t.string :emailable_type

      t.timestamps
    end

    add_index :emails, [:emailable_type, :emailable_id]
    add_index :emails, :email
  end
end
