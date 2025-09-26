class CreateCopyTasks < ActiveRecord::Migration
  def change
    create_table :copy_tasks do |t|

      t.boolean    :move
      t.integer    :user_id
      t.integer    :from_library_id
      t.integer    :to_library_id
      t.datetime   :started_at
      t.datetime   :finished_at

      t.timestamps
    end

    add_index :copy_tasks, :from_library_id
    add_index :copy_tasks, :to_library_id
    add_index :copy_tasks, :user_id

  end
end
