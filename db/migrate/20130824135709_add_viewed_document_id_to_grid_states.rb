class AddViewedDocumentIdToGridStates < ActiveRecord::Migration
  def change
    add_column :grid_states, :last_viewed_document_id, :integer
  end
end
