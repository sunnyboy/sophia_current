class CreateFileContents < ActiveRecord::Migration
  def change
    create_table :file_contents do |t|
      t.text :content, :limit => 16777215

      t.integer :contentable_id
      t.string  :contentable_type

    end

    add_index :file_contents, [:contentable_id, :contentable_type]
  end
end
