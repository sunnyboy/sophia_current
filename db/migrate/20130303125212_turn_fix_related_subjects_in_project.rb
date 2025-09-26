class TurnFixRelatedSubjectsInProject < ActiveRecord::Migration
  def change
    remove_column :projects, :related_subjects
    add_column     :projects, :contact_id, :integer
  end
end
