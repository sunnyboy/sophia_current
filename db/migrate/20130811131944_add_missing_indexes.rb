class AddMissingIndexes < ActiveRecord::Migration
  def change
    add_index :shares, :auto_group_sharing_id
    add_index :shares, :dynamic_saved_query_share_id
    add_index :documents, :author_id
    add_index :documents, :library_id
    add_index :documents, :document_type_id
    add_index :taggings, [:tagger_id, :tagger_type]
    add_index :auto_user_sharings, :employment_id
    add_index :auto_user_sharings, :share_to_employment_id
    add_index :contacts, :library_id
    add_index :saved_query_categories, :user_id
    add_index :saved_query_categories, :library_id
    add_index :document_versions, :document_id
    add_index :auto_group_sharings, [:employment_id, :group_id]
    add_index :auto_group_sharings, :group_id
    add_index :auto_group_sharings, :employment_id
    add_index :saved_query_shares, :saved_query_category_id
    add_index :document_types, :library_id
    add_index :groups, :library_id
    add_index :invitations, :invited_by_id
    add_index :invitations, :invitee_id
    add_index :invitations, :library_id
    add_index :users, :last_library_id
    add_index :users, :position_id
    add_index :projects, :library_id
    add_index :projects, :contact_id
  end
end