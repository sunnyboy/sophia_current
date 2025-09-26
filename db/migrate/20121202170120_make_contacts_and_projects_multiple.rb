class MakeContactsAndProjectsMultiple < ActiveRecord::Migration
  def up
    remove_column :documents, :project_id
    remove_column :documents, :sender_id
    remove_column :documents, :recipient_id

    create_table :documents_projects, :id => false do |t|
      t.integer :document_id
      t.integer :project_id
    end

    add_index :documents_projects, :document_id
    add_index :documents_projects, :project_id

    create_table :documents_recipients, :id => false do |t|
      t.integer :document_id
      t.integer :contact_id
    end

    add_index :documents_recipients, :document_id
    add_index :documents_recipients, :contact_id


    create_table :documents_senders, :id => false do |t|
      t.integer :document_id
      t.integer :contact_id
    end

    add_index :documents_senders, :document_id
    add_index :documents_senders, :contact_id
  end

  def down
    add_column :documents, :project_id,   :string
    add_column :documents, :sender_id,    :string
    add_column :documents, :recipient_id, :string

    drop_table :documents_projects
    drop_table :documents_recipients
    drop_table :documents_senders
  end
end
