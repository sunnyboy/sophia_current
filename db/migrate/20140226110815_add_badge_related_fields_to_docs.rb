class AddBadgeRelatedFieldsToDocs < ActiveRecord::Migration
  def change
    add_column :documents, :paid,   :integer
    add_column :documents, :filled, :integer
  end
end
