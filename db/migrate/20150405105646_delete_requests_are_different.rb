class DeleteRequestsAreDifferent < ActiveRecord::Migration
  def change
    add_column :deletion_requests, :caused_by_move, :boolean
  end
end
