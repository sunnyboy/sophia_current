class AddCollaborator < ActiveRecord::Migration
  def up
    execute %! update employments set role = 6 where role = 5 ! # author
    execute %! update employments set role = 5 where role = 4 ! # editor
    execute %! update employments set role = 4 where role = 3 ! # reader
  end

  def down
    execute %! update employments set role = 5 where role = 6 ! # author
    execute %! update employments set role = 4 where role = 5 ! # editor
    execute %! update employments set role = 3 where role = 4 ! # reader
  end
end
