class MakeDocumentsProjectsATableWithPrimaryKey < ActiveRecord::Migration
  def up
    drop_table :documents_projects

    create_table :documents_projects do |t|
      t.integer :document_id
      t.integer :project_id
      t.integer :document_amount_id
    end

    add_index :documents_projects, :document_id
    add_index :documents_projects, :project_id

  end

  def down
    drop_table :documents_projects

    create_table :documents_projects, :id => false do |t|
      t.integer :document_id
      t.integer :project_id
    end

    add_index :documents_projects, :document_id
    add_index :documents_projects, :project_id

  end
end
