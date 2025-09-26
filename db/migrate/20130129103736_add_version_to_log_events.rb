class AddVersionToLogEvents < ActiveRecord::Migration
  def change
    add_column :events, :version, :integer
    add_column :events, :document_public_name, :string
  end
end
