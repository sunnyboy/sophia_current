class CreateDocumentAmounts < ActiveRecord::Migration
  def change
    create_table :document_amounts do |t|
      t.decimal :amount, :precision => 8,  :scale => 2
      t.integer :vat
      t.decimal :netto, :precision => 8,  :scale => 2
      t.integer :project_id
      t.string :description
      t.string :note
      t.integer :document_id

      t.timestamps
    end
  end
end
