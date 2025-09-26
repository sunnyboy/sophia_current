class AddBookedAndImportDate < ActiveRecord::Migration
  def change
    add_column :documents, :imported_at, :datetime
    add_column :document_versions, :imported_at, :datetime

    add_column :documents, :booked, :boolean
    add_column :document_versions, :booked, :boolean

    add_column :documents, :dropbox_link, :string
    add_column :document_versions, :dropbox_link, :string

    add_column :users, :time_zone, :string
  end
end
