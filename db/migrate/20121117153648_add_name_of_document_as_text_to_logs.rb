class AddNameOfDocumentAsTextToLogs < ActiveRecord::Migration
  def change
    add_column :events, :document_name, :string
  end
end
